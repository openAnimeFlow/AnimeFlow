import Accelerate
import CoreVideo
import Foundation

#if os(iOS)
  import OpenGLES
#elseif os(macOS)
  import OpenGL.GL3
#endif

struct VideoFrame {
  let width: Int
  let height: Int
  private(set) var pixels: Data

  private init?(width: Int, height: Int, scale: Double) {
    guard width > 0, height > 0, scale.isFinite, scale > 0, scale <= 1 else {
      return nil
    }
    let scaledWidth = max(1, Int((Double(width) * scale).rounded()))
    let scaledHeight = max(1, Int((Double(height) * scale).rounded()))
    guard scaledWidth <= (32 * 1024 * 1024 / 4) / scaledHeight else { return nil }

    self.width = scaledWidth
    self.height = scaledHeight
    pixels = Data(count: scaledWidth * scaledHeight * 4)
  }

  static func read(pixelBuffer: CVPixelBuffer, scale: Double) -> VideoFrame? {
    let width = CVPixelBufferGetWidth(pixelBuffer)
    let height = CVPixelBufferGetHeight(pixelBuffer)
    guard var frame = VideoFrame(width: width, height: height, scale: scale),
      CVPixelBufferLockBaseAddress(pixelBuffer, .readOnly) == kCVReturnSuccess
    else { return nil }
    defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, .readOnly) }
    guard let base = CVPixelBufferGetBaseAddress(pixelBuffer) else { return nil }

    var source = vImage_Buffer(
      data: base, height: vImagePixelCount(height), width: vImagePixelCount(width),
      rowBytes: CVPixelBufferGetBytesPerRow(pixelBuffer)
    )
    let outputWidth = frame.width
    let outputHeight = frame.height
    let status = frame.pixels.withUnsafeMutableBytes { (bytes: UnsafeMutableRawBufferPointer) in
      var destination = vImage_Buffer(
        data: bytes.baseAddress!, height: vImagePixelCount(outputHeight),
        width: vImagePixelCount(outputWidth), rowBytes: outputWidth * 4
      )
      // vImage scales each of these four channels independently, preserving BGRA order.
      return vImageScale_ARGB8888(&source, &destination, nil, vImage_Flags(kvImageNoFlags))
    }
    return status == kvImageNoError ? frame : nil
  }

  // Called with the renderer's GL context current on the video worker.
  static func read(framebuffer: GLuint, pixelBuffer: CVPixelBuffer, scale: Double) -> VideoFrame? {
    let width = CVPixelBufferGetWidth(pixelBuffer)
    let height = CVPixelBufferGetHeight(pixelBuffer)
    guard var frame = VideoFrame(width: width, height: height, scale: scale) else { return nil }

    func getInteger(_ parameter: Int32) -> GLint {
      var value: GLint = 0
      glGetIntegerv(GLenum(parameter), &value)
      return value
    }
    let readFBO = GLuint(bitPattern: getInteger(GL_READ_FRAMEBUFFER_BINDING))
    let drawFBO = GLuint(bitPattern: getInteger(GL_DRAW_FRAMEBUFFER_BINDING))
    let renderBuffer = GLuint(bitPattern: getInteger(GL_RENDERBUFFER_BINDING))
    let packBuffer = GLuint(bitPattern: getInteger(GL_PIXEL_PACK_BUFFER_BINDING))
    let packParameters = [GL_PACK_ALIGNMENT, GL_PACK_ROW_LENGTH, GL_PACK_SKIP_ROWS, GL_PACK_SKIP_PIXELS]
    let packValues = packParameters.map(getInteger)
    let scissorEnabled = glIsEnabled(GLenum(GL_SCISSOR_TEST)) != GLboolean(GL_FALSE)
    var targetFBO: GLuint = 0
    var targetBuffer: GLuint = 0
    defer {
      glBindFramebuffer(GLenum(GL_READ_FRAMEBUFFER), readFBO)
      glBindFramebuffer(GLenum(GL_DRAW_FRAMEBUFFER), drawFBO)
      glBindRenderbuffer(GLenum(GL_RENDERBUFFER), renderBuffer)
      glBindBuffer(GLenum(GL_PIXEL_PACK_BUFFER), packBuffer)
      for (parameter, value) in zip(packParameters, packValues) {
        glPixelStorei(GLenum(parameter), value)
      }
      if scissorEnabled { glEnable(GLenum(GL_SCISSOR_TEST)) }
      glDeleteFramebuffers(1, &targetFBO)
      glDeleteRenderbuffers(1, &targetBuffer)
    }

    let outputWidth = GLsizei(frame.width)
    let outputHeight = GLsizei(frame.height)
    glBindFramebuffer(GLenum(GL_READ_FRAMEBUFFER), framebuffer)
    if frame.width != width || frame.height != height {
      glGenFramebuffers(1, &targetFBO)
      glGenRenderbuffers(1, &targetBuffer)
      guard targetFBO != 0, targetBuffer != 0 else { return nil }
      glBindRenderbuffer(GLenum(GL_RENDERBUFFER), targetBuffer)
      glRenderbufferStorage(GLenum(GL_RENDERBUFFER), GLenum(GL_RGBA8), outputWidth, outputHeight)
      glBindFramebuffer(GLenum(GL_DRAW_FRAMEBUFFER), targetFBO)
      glFramebufferRenderbuffer(
        GLenum(GL_DRAW_FRAMEBUFFER), GLenum(GL_COLOR_ATTACHMENT0),
        GLenum(GL_RENDERBUFFER), targetBuffer
      )
      guard glCheckFramebufferStatus(GLenum(GL_DRAW_FRAMEBUFFER)) == GLenum(GL_FRAMEBUFFER_COMPLETE)
      else { return nil }
      glDisable(GLenum(GL_SCISSOR_TEST))
      glBlitFramebuffer(
        0, 0, GLsizei(width), GLsizei(height), 0, 0, outputWidth, outputHeight,
        GLbitfield(GL_COLOR_BUFFER_BIT), GLenum(GL_LINEAR)
      )
      guard glGetError() == GLenum(GL_NO_ERROR) else { return nil }
      glBindFramebuffer(GLenum(GL_READ_FRAMEBUFFER), targetFBO)
    }

    glBindBuffer(GLenum(GL_PIXEL_PACK_BUFFER), 0)
    glPixelStorei(GLenum(GL_PACK_ALIGNMENT), 1)
    glPixelStorei(GLenum(GL_PACK_ROW_LENGTH), 0)
    glPixelStorei(GLenum(GL_PACK_SKIP_ROWS), 0)
    glPixelStorei(GLenum(GL_PACK_SKIP_PIXELS), 0)
    let success = frame.pixels.withUnsafeMutableBytes { (bytes: UnsafeMutableRawBufferPointer) in
      // mpv renders into the same row order used by Flutter's pixel buffers.
      glReadPixels(0, 0, outputWidth, outputHeight, GLenum(GL_RGBA), GLenum(GL_UNSIGNED_BYTE), bytes.baseAddress!)
      guard glGetError() == GLenum(GL_NO_ERROR) else { return false }
      for index in stride(from: 0, to: bytes.count, by: 4) {
        let red = bytes[index]
        bytes[index] = bytes[index + 2]
        bytes[index + 2] = red
        bytes[index + 3] = 255
      }
      return true
    }
    return success ? frame : nil
  }
}
