import 'dart:ffi' hide Size;

import 'package:ffi/ffi.dart';

import 'package:win32/win32.dart' as win32;

/// Get windows target build number.
///
/// [Note]
/// Please use this function wrapped with `Platform.isWindows`.
int getWindowsTargetBuildNumber_() {
  final rtlGetVersion = DynamicLibrary.open('ntdll.dll').lookupFunction<
      Void Function(Pointer<win32.OSVERSIONINFOEX>),
      void Function(Pointer<win32.OSVERSIONINFOEX>)>('RtlGetVersion');
  final osVersionInfo = _getOSVERSIONINFOEXPointer();
  rtlGetVersion(osVersionInfo);
  int buildNumber = osVersionInfo.ref.dwBuildNumber;
  calloc.free(osVersionInfo);
  return buildNumber;
}

/// Get the lines a wheel notch scrolls, as Flutter's Windows embedder reads them.
///
/// [Note]
/// Please use this function wrapped with `Platform.isWindows`.
int getWheelScrollLines_() {
  const spiGetWheelScrollLines = 0x0068;
  final lines = calloc<Uint32>()..value = 3;
  win32.SystemParametersInfo(spiGetWheelScrollLines, 0, lines, 0);
  final value = lines.value;
  calloc.free(lines);
  return value;
}

/// Get entry [index] of the Windows accent palette as 0xRRGGBB, or null.
/// The palette goes from light to dark, with the accent itself at 3.
///
/// [Note]
/// Please use this function wrapped with `Platform.isWindows`.
int? getAccentRgb_(int index) {
  const rrfRtRegBinary = 0x00000008;
  const paletteSize = 32;
  final key = r'Software\Microsoft\Windows\CurrentVersion\Explorer\Accent'
      .toNativeUtf16();
  final name = 'AccentPalette'.toNativeUtf16();
  final data = calloc<Uint8>(paletteSize);
  final size = calloc<Uint32>()..value = paletteSize;
  try {
    final result = win32.RegGetValue(win32.HKEY_CURRENT_USER, key, name,
        rrfRtRegBinary, nullptr, data, size);
    if (result != 0 || size.value != paletteSize) return null;
    final at = index * 4;
    return data[at] << 16 | data[at + 1] << 8 | data[at + 2];
  } finally {
    calloc.free(key);
    calloc.free(name);
    calloc.free(data);
    calloc.free(size);
  }
}

/// Get Windows OS version pointer
///
/// [Note]
/// Please use this function wrapped with `Platform.isWindows`.
Pointer<win32.OSVERSIONINFOEX> _getOSVERSIONINFOEXPointer() {
  final pointer = calloc<win32.OSVERSIONINFOEX>();
  pointer.ref
    ..dwOSVersionInfoSize = sizeOf<win32.OSVERSIONINFOEX>()
    ..dwBuildNumber = 0
    ..dwMajorVersion = 0
    ..dwMinorVersion = 0
    ..dwPlatformId = 0
    ..szCSDVersion = ''
    ..wServicePackMajor = 0
    ..wServicePackMinor = 0
    ..wSuiteMask = 0
    ..wProductType = 0
    ..wReserved = 0;
  return pointer;
}
