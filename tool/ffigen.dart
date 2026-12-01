import 'dart:io';

import 'package:ffigen/ffigen.dart';

/// 在 macOS 上运行 dart run tool/ffigen.dart，或通过 SDKROOT 指定 Darwin SDK。
void main() {
  final sdk = Platform.environment['SDKROOT'] ??
      (Process.runSync('xcrun', ['--sdk', 'macosx', '--show-sdk-path']).stdout
              as String)
          .trim();
  final headers = Directory(sdk).uri.resolve('usr/include/');
  final clang = Platform.environment['LIBCLANG_PATH'];
  FfiGenerator(
    headers: Headers(
      entryPoints: [
        headers.resolve('sys/sysctl.h'),
        headers.resolve('net/route.h'),
        headers.resolve('net/if.h'),
        headers.resolve('sys/socket.h'),
        headers.resolve('sys/errno.h'),
      ],
      compilerOptions: ['-target', 'arm64-apple-darwin', '-isysroot', sdk],
    ),
    functions: Functions(
      include: Declarations.includeSet({'sysctl', '__error'}),
      rename: (d) =>
          d.originalName == '__error' ? 'errnoAddress' : d.originalName,
    ),
    structs: Structs.includeSet({'if_msghdr2'}),
    macros: Macros.includeSet({
      'CTL_NET',
      'PF_ROUTE',
      'NET_RT_IFLIST2',
      'RTM_IFINFO2',
      'IFF_UP',
      'IFF_LOOPBACK',
      'RTM_VERSION',
      'ENOMEM',
    }),
    output: Output(
      dartFile: Platform.script
          .resolve('../lib/core/network_speed/platform/darwin_network.g.dart'),
      style: const DynamicLibraryBindings(wrapperName: 'DarwinNetwork'),
    ),
  ).generate(libclangDylib: clang == null ? null : Uri.file(clang));
}
