import 'dart:ffi';

/// Mappers for [Abi].
extension AbiMappers on Abi {
  /// Converts to appcast file name.
  String toAppcastFileName() => switch (this) {
    Abi.linuxArm64 => 'linux-arm64.xml',
    Abi.linuxX64 => 'linux-x64.xml',
    Abi.macosArm64 || Abi.macosX64 => 'macos-universal.xml',
    Abi.windowsArm64 => 'windows-arm64.xml',
    Abi.windowsX64 => 'windows-x64.xml',
    _ => throw UnimplementedError(),
  };
}
