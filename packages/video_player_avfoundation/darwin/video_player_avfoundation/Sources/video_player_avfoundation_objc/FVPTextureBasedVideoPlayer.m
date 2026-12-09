// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

#import "./include/video_player_avfoundation_objc/FVPTextureBasedVideoPlayer.h"
#import "./include/video_player_avfoundation_objc/FVPTextureBasedVideoPlayer_Test.h"
#import "./include/video_player_avfoundation_objc/FVPMetalVideoEffect.h"
#import "./include/video_player_avfoundation_objc/FVPShaderBundle.h"

#import <Accelerate/Accelerate.h>
#import <math.h>
#import <os/lock.h>

static FVPNativeVideoFrame *FVPReadVideoFrame(CVPixelBufferRef buffer, CMTime time, double scale) {
  if (CVPixelBufferGetPixelFormatType(buffer) != kCVPixelFormatType_32BGRA) {
    return nil;
  }
  size_t sourceWidth = CVPixelBufferGetWidth(buffer);
  size_t sourceHeight = CVPixelBufferGetHeight(buffer);
  size_t width = MAX(1, (size_t)llround(sourceWidth * scale));
  size_t height = MAX(1, (size_t)llround(sourceHeight * scale));
  const size_t maxPixels = 8 * 1024 * 1024;
  if (sourceWidth == 0 || sourceHeight == 0 || width > maxPixels / height ||
      CVPixelBufferLockBaseAddress(buffer, kCVPixelBufferLock_ReadOnly) != kCVReturnSuccess) {
    return nil;
  }

  void *baseAddress = CVPixelBufferGetBaseAddress(buffer);
  if (!baseAddress) {
    CVPixelBufferUnlockBaseAddress(buffer, kCVPixelBufferLock_ReadOnly);
    return nil;
  }
  NSMutableData *pixels = [NSMutableData dataWithLength:width * height * 4];
  vImage_Buffer source = {baseAddress, sourceHeight, sourceWidth,
                          CVPixelBufferGetBytesPerRow(buffer)};
  vImage_Buffer destination = {pixels.mutableBytes, height, width, width * 4};
  // vImage scales each channel independently, preserving the B, G, R byte order.
  vImage_Error status = vImageScale_ARGB8888(&source, &destination, NULL, kvImageNoFlags);
  CVPixelBufferUnlockBaseAddress(buffer, kCVPixelBufferLock_ReadOnly);
  if (status != kvImageNoError) {
    return nil;
  }

  int64_t positionMs = CMTimeConvertScale(time, 1000, kCMTimeRoundingMethod_RoundTowardZero).value;
  return [FVPNativeVideoFrame makeWithWidth:width
                                    height:height
                                 bgrxBytes:[FlutterStandardTypedData typedDataWithBytes:pixels]
                                positionMs:MAX(0, positionMs)];
}

@interface FVPTextureBasedVideoPlayer ()
@property(nonatomic, strong) FVPMetalVideoEffect *videoEffect;
// The updater that drives callbacks to the engine to indicate that a new frame is ready.
@property(nonatomic) FVPFrameUpdater *frameUpdater;
// The display link that drives frameUpdater.
@property(nonatomic) NSObject<FVPDisplayLink> *displayLink;
// The latest buffer obtained from video output. This is stored so that it can be returned from
// copyPixelBuffer again if nothing new is available, since the engine has undefined behavior when
// returning NULL.
@property(nonatomic) CVPixelBufferRef latestPixelBuffer;
// The time that represents when the next frame displays.
@property(nonatomic) CFTimeInterval targetTime;
// Whether to enqueue textureFrameAvailable from copyPixelBuffer.
@property(nonatomic) BOOL selfRefresh;
// The time that represents the start of average frame duration measurement.
@property(nonatomic) CFTimeInterval startTime;
// The number of frames since the start of average frame duration measurement.
@property(nonatomic) int framesCount;
// The latest frame duration since there was significant change.
@property(nonatomic) CFTimeInterval latestDuration;
// Whether a new frame needs to be provided to the engine regardless of the current play/pause state
// (e.g., after a seek while paused). If YES, the display link should continue to run until the next
// frame is successfully provided.
@property(nonatomic, assign) BOOL waitingForFrame;

/// Ensures that the frame updater runs until a frame is rendered, regardless of play/pause state.
- (void)expectFrame;
@end

@implementation FVPTextureBasedVideoPlayer {
  // Protects the buffer/time pair shared between the raster and platform threads.
  os_unfair_lock _frameLock;
  CMTime _latestFrameTime;
  NSUInteger _frameRevision;
  BOOL _readingVideoFrame;
}

- (instancetype)initWithPlayerItem:(NSObject<FVPAVPlayerItem> *)item
                      frameUpdater:(FVPFrameUpdater *)frameUpdater
                       displayLink:(NSObject<FVPDisplayLink> *)displayLink
                         avFactory:(id<FVPAVFactory>)avFactory
                      viewProvider:(NSObject<FVPViewProvider> *)viewProvider {
  self = [super initWithPlayerItem:item avFactory:avFactory viewProvider:viewProvider];

  if (self) {
    _frameLock = OS_UNFAIR_LOCK_INIT;
    _frameUpdater = frameUpdater;
    _displayLink = displayLink;
    _frameUpdater.displayLink = _displayLink;
    _selfRefresh = true;

    // This is to fix 2 bugs: 1. blank video for encrypted video streams on iOS 16
    // (https://github.com/flutter/flutter/issues/111457) and 2. swapped width and height for some
    // video streams (not just iOS 16).  (https://github.com/flutter/flutter/issues/109116). An
    // invisible AVPlayerLayer is used to overwrite the protection of pixel buffers in those streams
    // for issue #1, and restore the correct width and height for issue #2.
    _playerLayer = [AVPlayerLayer playerLayerWithPlayer:self.player];
#if TARGET_OS_IOS
    CALayer *flutterLayer = viewProvider.viewController.view.layer;
#else
    CALayer *flutterLayer = viewProvider.view.layer;
#endif
    [flutterLayer addSublayer:self.playerLayer];
  }
  return self;
}

- (void)dealloc {
  [_videoEffect dispose];
  CVBufferRelease(_latestPixelBuffer);
}

- (BOOL)enableVideoEffects:(NSString *)configuration error:(NSError **)error {
  FVPMetalVideoEffect *effect = [[FVPMetalVideoEffect alloc] initWithConfiguration:configuration error:error];
  if (!effect) return NO;
  __weak FVPTextureBasedVideoPlayer *weakSelf = self;
  effect.onFrameAvailable = ^{
    FVPTextureBasedVideoPlayer *player = weakSelf;
    if (player && !player.disposed) {
      [player.frameUpdater.registry textureFrameAvailable:player.frameUpdater.textureIdentifier];
    }
  };
  effect.onError = ^(NSString *message) {
    FVPTextureBasedVideoPlayer *player = weakSelf;
    if (player && !player.disposed) [player.eventListener videoPlayerDidErrorWithMessage:message];
  };
  self.videoEffect = effect;
  return YES;
}

- (BOOL)setVideoEffectConfiguration:(NSString *)configuration error:(NSError **)error {
  if (!self.videoEffect || self.disposed) {
    if (error) *error = FVPShaderError(@"Video effects must be enabled at player creation");
    return NO;
  }
  if (![self.videoEffect setConfiguration:configuration error:error]) return NO;
  // Process the cached source even while paused; the worker publishes a second notification.
  [self.frameUpdater.registry textureFrameAvailable:self.frameUpdater.textureIdentifier];
  return YES;
}

- (void)setTextureIdentifier:(int64_t)textureIdentifier {
  self.frameUpdater.textureIdentifier = textureIdentifier;

  // Ensure that the first frame is drawn once available, even if the video isn't played, since
  // the engine is now expecting the texture to be populated.
  [self expectFrame];
}

- (void)expectFrame {
  self.waitingForFrame = YES;

  _displayLink.running = YES;
}

#pragma mark - Overrides

- (void)updatePlayingState {
  [super updatePlayingState];
  // If the texture is still waiting for an expected frame, the display link needs to keep
  // running until it arrives regardless of the play/pause state.
  _displayLink.running = self.isPlaying || self.waitingForFrame;
}

- (void)seekTo:(NSInteger)position completion:(void (^)(FlutterError *_Nullable))completion {
  CMTime previousCMTime = self.player.currentTime;
  [super seekTo:position
      completion:^(FlutterError *error) {
        if (CMTimeCompare(self.player.currentTime, previousCMTime) != 0) {
          os_unfair_lock_lock(&self->_frameLock);
          self->_frameRevision++;
          self->_latestFrameTime = kCMTimeInvalid;
          os_unfair_lock_unlock(&self->_frameLock);

          // Ensure that a frame is drawn once available, even if currently paused. In theory a
          // race is possible here where the new frame has already drawn by the time this code
          // runs, and the display link stays on indefinitely, but that should be relatively
          // harmless. This must use the display link rather than just informing the engine that a
          // new frame is available because the seek completing doesn't guarantee that the pixel
          // buffer is already available.
          [self expectFrame];
        }

        if (completion) {
          completion(error);
        }
      }];
}

- (void)readVideoFrameWithScale:(double)scale
                    completion:(void (^)(FVPNativeVideoFrame *_Nullable,
                                         FlutterError *_Nullable))completion {
  if (self.disposed || _readingVideoFrame || !isfinite(scale) || scale <= 0 || scale > 1) {
    completion(nil, nil);
    return;
  }

  os_unfair_lock_lock(&_frameLock);
  CMTime time = _latestFrameTime;
  NSUInteger revision = _frameRevision;
  CVPixelBufferRef buffer =
      _latestPixelBuffer && CMTIME_IS_NUMERIC(time) ? CVBufferRetain(_latestPixelBuffer) : NULL;
  os_unfair_lock_unlock(&_frameLock);
  if (!buffer) {
    completion(nil, nil);
    return;
  }

  _readingVideoFrame = YES;
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
    FVPNativeVideoFrame *frame = FVPReadVideoFrame(buffer, time, scale);
    CVBufferRelease(buffer);
    dispatch_async(dispatch_get_main_queue(), ^{
      self->_readingVideoFrame = NO;
      // Seeks update the revision on the platform thread, where replies are delivered.
      completion(!self.disposed && revision == self->_frameRevision ? frame : nil, nil);
    });
  });
}

- (void)disposeWithError:(FlutterError *_Nullable *_Nonnull)error {
  [self.videoEffect dispose];
  [super disposeWithError:error];

  [self.playerLayer removeFromSuperlayer];

  _displayLink.running = NO;
  _displayLink = nil;
}

#pragma mark - FlutterTexture

- (CVPixelBufferRef)copyPixelBuffer {
  // If the difference between target time and current time is longer than this fraction of frame
  // duration then reset target time.
  const float resetThreshold = 0.5;

  // Ensure video sampling at regular intervals. This function is not called at exact time intervals
  // so CACurrentMediaTime returns irregular timestamps which causes missed video frames. The range
  // outside of which targetTime is reset should be narrow enough to make possible lag as small as
  // possible and at the same time wide enough to avoid too frequent resets which would lead to
  // irregular sampling.
  // TODO: Ideally there would be a targetTimestamp of display link used by the flutter engine.
  // https://github.com/flutter/flutter/issues/159087
  CFTimeInterval currentTime = CACurrentMediaTime();
  CFTimeInterval duration = self.frameUpdater.frameDuration;
  if (fabs(self.targetTime - currentTime) > duration * resetThreshold) {
    self.targetTime = currentTime;
  }
  self.targetTime += duration;

  CVPixelBufferRef buffer = NULL;
  os_unfair_lock_lock(&_frameLock);
  NSUInteger revision = _frameRevision;
  os_unfair_lock_unlock(&_frameLock);
  CMTime outputItemTime = [self.pixelBufferSource itemTimeForHostTime:self.targetTime];
  if ([self.pixelBufferSource hasNewPixelBufferForItemTime:outputItemTime]) {
    CMTime displayTime = kCMTimeInvalid;
    buffer = [self.pixelBufferSource copyPixelBufferForItemTime:outputItemTime
                                             itemTimeForDisplay:&displayTime];
    if (buffer) {
      if (!CMTIME_IS_NUMERIC(displayTime)) {
        displayTime = outputItemTime;
      }
      os_unfair_lock_lock(&_frameLock);
      CVPixelBufferRef previous = _latestPixelBuffer;
      _latestPixelBuffer = buffer;
      _latestFrameTime = revision == _frameRevision ? displayTime : kCMTimeInvalid;
      os_unfair_lock_unlock(&_frameLock);
      // The cached buffer takes ownership of the reference returned by AVFoundation.
      CVBufferRelease(previous);
    }
  }

  if (self.waitingForFrame && buffer) {
    self.waitingForFrame = NO;
    // If the display link was only running temporarily to pick up a new frame while the video was
    // paused, stop it again.
    if (!self.isPlaying) {
      self.displayLink.running = NO;
    }
  }

  // Calling textureFrameAvailable only from within displayLinkFired would require a non-trivial
  // solution to minimize missed video frames due to race between displayLinkFired, copyPixelBuffer
  // and place where is _textureFrameAvailable reset to false in the flutter engine.
  // TODO: Ideally FlutterTexture would support mode of operation where the copyPixelBuffer is
  // called always or some other alternative, instead of on demand by calling textureFrameAvailable.
  // https://github.com/flutter/flutter/issues/159162
  if (self.displayLink.running && self.selfRefresh) {
    // The number of frames over which to measure average frame duration.
    const int windowSize = 10;
    // If measured average frame duration is shorter than this fraction of frame duration obtained
    // from display link then rely solely on refreshes from display link.
    const float durationThreshold = 0.5;
    // If duration changes by this fraction or more then reset average frame duration measurement.
    const float resetFraction = 0.01;

    if (fabs(duration - self.latestDuration) >= self.latestDuration * resetFraction) {
      self.startTime = currentTime;
      self.framesCount = 0;
      self.latestDuration = duration;
    }
    if (self.framesCount == windowSize) {
      CFTimeInterval averageDuration = (currentTime - self.startTime) / windowSize;
      if (averageDuration < duration * durationThreshold) {
        NSLog(@"Warning: measured average duration between frames is unexpectedly short (%f/%f), "
              @"please report this to "
              @"https://github.com/flutter/flutter/issues.",
              averageDuration, duration);
        self.selfRefresh = false;
      }
      self.startTime = currentTime;
      self.framesCount = 0;
    }
    self.framesCount++;

    dispatch_async(dispatch_get_main_queue(), ^{
      [self.frameUpdater.registry textureFrameAvailable:self.frameUpdater.textureIdentifier];
    });
  }

  // Add a retain for the engine, since the copyPixelBufferForItemTime has already been accounted
  // for, and the engine expects an owning reference.
  if (self.videoEffect && self.latestPixelBuffer) {
    return [self.videoEffect copyPixelBuffer:self.latestPixelBuffer];
  }
  return CVBufferRetain(self.latestPixelBuffer);
}

- (void)onTextureUnregistered:(NSObject<FlutterTexture> *)texture {
  dispatch_async(dispatch_get_main_queue(), ^{
    if (!self.disposed) {
      FlutterError *error;
      [self disposeWithError:&error];
    }
  });
}

@end
