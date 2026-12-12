// Converts the Anime4K and FSR MPV presets to GLES 3.
// Run from the repository root; --check verifies the committed assets without writing.
import 'dart:io';
import 'dart:convert';

void main(List<String> arguments) {
  final check = arguments.contains('--check');
  // Read the MPV preset itself so its file order cannot silently diverge.
  final preset = File(
          'lib/features/play/infrastructure/player/media_kit/mpv_upscale_shaders.dart')
      .readAsStringSync();
  List<String> sources(String name) {
    final list = RegExp('_${name}Shaders = ' r'\[([\s\S]*?)\];')
        .firstMatch(preset)!
        .group(1)!;
    return RegExp(r"'([^']+\.glsl)'")
        .allMatches(list)
        .map((m) => m.group(1)!)
        .toList();
  }

  final names = sources('efficiency');
  if (names.length != 7) {
    throw StateError('Review the changed MPV efficiency preset');
  }
  final efficiency = generatePreset('efficiency', names, check,
      sourceDirectory: 'assets/shaders/media_kit/common');
  // Reuse the existing compiled shader sources in MPV preset order.
  final lightweight = <Map<String, Object>>[];
  for (final source in sources('lightweight')) {
    final passes = efficiency.where((pass) => pass['source'] == source);
    if (passes.isEmpty) throw StateError('Missing efficiency shader: $source');
    lightweight.addAll(passes);
  }
  writeManifest('lightweight', lightweight, check);
  generatePreset('low_power', const ['FSR_1_0.glsl'], check,
      sourceDirectory: 'assets/shaders/common',
      assets: const ['fsr_easu.glsl', 'fsr_rcas.glsl']);
}

List<Map<String, Object>> generatePreset(String preset, List<String> names, bool check,
    {required String sourceDirectory, List<String>? assets}) {
  const output = 'assets/shaders/video_player/android';
  final passes = <Map<String, Object>>[];
  for (final name in names) {
    final sourcePath = '$sourceDirectory/$name';
    final source = File(sourcePath).readAsStringSync().replaceAll('\r\n', '\n');
    final sections = source.split('//!DESC ');
    final license = sections.first.trimRight();
    for (final section in sections.skip(1)) {
      final lines = section.trimRight().split('\n');
      final directives = <String, List<String>>{};
      for (final line in lines.where((l) => l.startsWith('//!'))) {
        final space = line.indexOf(' ');
        final key = line.substring(3, space);
        if (!{'HOOK', 'BIND', 'SAVE', 'WIDTH', 'HEIGHT', 'WHEN', 'COMPONENTS'}
            .contains(key)) {
          throw StateError('Unsupported directive in $name: $line');
        }
        directives.putIfAbsent(key, () => []).add(line.substring(space + 1));
      }
      String value(String key, String fallback) =>
          directives[key]?.single ?? fallback;
      final hook = value('HOOK', '');
      if (hook != 'MAIN' && hook != 'PREKERNEL') {
        throw StateError('Unsupported hook $hook');
      }
      final kernel =
          lines.skip(1).where((l) => !l.startsWith('//!')).join('\n');
      final bindings = <Map<String, Object>>[];
      final aliases = StringBuffer();
      if (preset == 'low_power') {
        aliases.writeln('precision highp int;');
        aliases.writeln('precision highp sampler2D;');
      }
      // MPV also exposes the hook point name when HOOKED is bound (e.g. MAIN_texOff).
      final allowed = {...?directives['BIND']};
      if (allowed.contains('HOOKED')) allowed.add(hook);
      final used = RegExp(r'\b(\w+)_(texOff|tex|pos|size|pt)\b')
          .allMatches(kernel)
          .map((m) => m.group(1)!)
          .toSet();
      for (final binding in used) {
        if (!allowed.contains(binding)) {
          throw StateError('Unbound texture $binding in $name');
        }
        final sampler =
            RegExp('\\b${binding}_(texOff|tex)\\b').hasMatch(kernel);
        final dimensions =
            RegExp('\\b${binding}_(texOff|size|pt)\\b').hasMatch(kernel);
        bindings.add(
            {'name': binding, 'sampler': sampler, 'dimensions': dimensions});
        if (sampler) aliases.writeln('uniform sampler2D u_$binding;');
        if (dimensions) aliases.writeln('uniform vec2 s_$binding;');
        aliases.writeln('''#define ${binding}_pos vTexCoord
#define ${binding}_size s_$binding
#define ${binding}_pt (vec2(1.0) / s_$binding)
#define ${binding}_tex(pos) texture(u_$binding, pos)
#define ${binding}_texOff(offset) texture(u_$binding, vTexCoord + (offset) / s_$binding)''');
      }
      final asset = assets?[passes.length] ?? '${preset}_${passes.length}.glsl';
      writeGenerated(
          '$output/$asset',
          '''#version 300 es
$license

// Generated from $sourcePath. Do not edit.
// ${lines.first}
precision highp float;
in vec2 vTexCoord;
out vec4 outColor;
$aliases
$kernel
void main() { outColor = hook(); }
''',
          check);
      passes.add({
        'asset': asset,
        'source': name,
        'description': lines.first,
        'hook': hook,
        'bindings': bindings,
        'save': value('SAVE', 'HOOKED'),
        'width': value('WIDTH', 'HOOKED.w'),
        'height': value('HEIGHT', 'HOOKED.h'),
        // VideoPlayer only sharpens frames that EASU enlarged. MAIN is the
        // previous pass output, while NATIVE keeps the original dimensions.
        'when': asset == 'fsr_rcas.glsl'
            ? 'MAIN.w NATIVE.w > MAIN.h NATIVE.h > *'
            : value('WHEN', '1'),
        'components': int.parse(value('COMPONENTS', '4')),
      });
    }
  }
  if (assets != null && passes.length != assets.length) {
    throw StateError('Unexpected pass count for $preset');
  }
  // Hook scheduling, not textual file order: PREKERNEL runs after all MAIN passes.
  final ordered = [
    for (final hook in ['MAIN', 'PREKERNEL'])
      ...passes.where((p) => p['hook'] == hook)
  ];
  writeManifest(preset, ordered, check);
  return ordered;
}

void writeManifest(
    String preset, List<Map<String, Object>> ordered, bool check) {
  writeGenerated('assets/shaders/video_player/android/$preset.json',
      '${const JsonEncoder.withIndent('  ').convert(ordered)}\n', check);
  stdout.writeln('$preset: ${ordered.length} passes verified.');
}

void writeGenerated(String path, String contents, bool check) {
  contents = contents.split('\n').map((line) => line.trimRight()).join('\n');
  final file = File(path);
  if (file.existsSync() &&
      file.readAsStringSync().replaceAll('\r\n', '\n') == contents) {
    return;
  }
  if (check) {
    throw StateError('$path is stale; rerun its shader asset generator');
  }
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(contents);
}
