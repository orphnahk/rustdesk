import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/classic_theme.dart';

/// Thin outlined icons for the classic layout, in place of the filled ones of
/// the original layout.
class ClassicIcons {
  static const _assets = <String, IconData>{
    'assets/actions.svg': Icons.bolt_outlined,
    'assets/actions_mobile.svg': Icons.phone_android_outlined,
    'assets/call_wait.svg': Icons.phone_in_talk_outlined,
    'assets/chat.svg': Icons.chat_bubble_outline,
    'assets/chat2.svg': Icons.chat_bubble_outline,
    'assets/close.svg': Icons.close,
    'assets/display.svg': Icons.desktop_windows_outlined,
    'assets/file_transfer.svg': Icons.folder_outlined,
    'assets/keyboard_mouse.svg': Icons.keyboard_outlined,
    'assets/message_24dp_5F6368.svg': Icons.chat_bubble_outline,
    'assets/rec.svg': Icons.radio_button_checked,
    'assets/voice_call.svg': Icons.call_outlined,
  };

  static final _icons = <IconData, IconData>{
    Icons.access_time_filled: Icons.schedule,
    Icons.star: Icons.star_outline,
    Icons.explore: Icons.explore_outlined,
    IconFont.addressBook: Icons.contacts_outlined,
    IconFont.deviceGroupFill: Icons.devices_outlined,
    Icons.build_sharp: Icons.settings_outlined,
    Icons.build_outlined: Icons.settings_outlined,
    Icons.home_sharp: Icons.home_outlined,
    Icons.keyboard: Icons.keyboard_outlined,
    Icons.assignment_rounded: Icons.content_paste_outlined,
    Icons.volume_up_rounded: Icons.volume_up_outlined,
    Icons.upload_file_rounded: Icons.upload_file_outlined,
    Icons.restart_alt_rounded: Icons.restart_alt_outlined,
    Icons.videocam_rounded: Icons.videocam_outlined,
    Icons.block: Icons.block_outlined,
    Icons.visibility_off: Icons.visibility_off_outlined,
  };

  /// The icon that stands in for [asset], or null to draw the asset itself.
  static Widget? asset(String? asset, {required Color color, double? box}) {
    final icon = ClassicTheme.enabled ? _assets[asset] : null;
    if (icon == null) return null;
    return SizedBox(
        width: box, height: box, child: Icon(icon, size: 20, color: color));
  }

  static IconData? of(IconData? icon) =>
      ClassicTheme.enabled ? _icons[icon] ?? icon : icon;
}
