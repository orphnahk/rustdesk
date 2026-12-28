import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/classic_theme.dart';
import 'package:flutter_hbb/common/widgets/animated_rotation_widget.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

/// ID and one-time password of this computer, for the classic layout.
class ClassicDeskPanel extends StatelessWidget {
  const ClassicDeskPanel({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final p = ClassicPalette.of(context);
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(builder: (context, model, _) {
        final showOneTime = model.approveMode != 'click' &&
            model.verificationMethod != kUsePermanentPassword;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: p.card,
            border: Border.all(color: p.border),
            borderRadius: BorderRadius.circular(ClassicTheme.cardRadius),
          ),
          child: Wrap(
            spacing: 40,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _field(
                p,
                label: 'Your Desktop',
                controller: model.serverId,
                fontSize: 28,
                actions: [_copy(p, model.serverId)],
              ),
              _field(
                p,
                label: 'One-time Password',
                controller: model.serverPasswd,
                fontSize: 20,
                actions: [
                  if (showOneTime) ...[
                    AnimatedRotationWidget(
                      onPressed: () => bind.mainUpdateTemporaryPassword(),
                      child: Tooltip(
                        message: translate('Refresh Password'),
                        child: Icon(Icons.refresh,
                            size: 18, color: p.textSecondary),
                      ),
                    ).paddingAll(4),
                    _copy(p, model.serverPasswd),
                  ],
                ],
              ),
              if (!bind.isDisableSettings())
                TextButton.icon(
                  icon: Icon(Icons.lock_outline,
                      size: 17, color: p.textSecondary),
                  label: Text(translate('Set permanent password'),
                      style: TextStyle(color: p.textSecondary, fontSize: 13)),
                  onPressed: () =>
                      DesktopSettingPage.switch2page(SettingsTabKey.safety),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _field(ClassicPalette p,
      {required String label,
      required TextEditingController controller,
      required double fontSize,
      required List<Widget> actions}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(translate(label),
            style: TextStyle(fontSize: 13, color: p.textSecondary)),
        SizedBox(
          height: 40,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (_, value, __) => SelectableText(value.text,
                    maxLines: 1,
                    style: TextStyle(fontSize: fontSize, color: p.text)),
              ),
              const SizedBox(width: 8),
              ...actions,
            ],
          ),
        ),
      ],
    );
  }

  Widget _copy(ClassicPalette p, TextEditingController controller) => InkWell(
        borderRadius: BorderRadius.circular(ClassicTheme.radius),
        onTap: () {
          Clipboard.setData(ClipboardData(text: controller.text));
          showToast(translate('Copied'));
        },
        child: Icon(Icons.copy, size: 16, color: p.textSecondary).paddingAll(5),
      );
}

/// Install, update and permission notices as one row, for the classic layout.
class ClassicNotice extends StatelessWidget {
  final String title;
  final String content;
  final String btnText;
  final VoidCallback onPressed;
  final String? help;
  final VoidCallback? onHelp;
  final VoidCallback? onClose;

  const ClassicNotice({
    Key? key,
    required this.title,
    required this.content,
    required this.btnText,
    required this.onPressed,
    this.help,
    this.onHelp,
    this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final p = ClassicPalette.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      decoration: BoxDecoration(
        color: p.card,
        border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(ClassicTheme.cardRadius),
      ),
      child: Row(children: [
        Icon(Icons.info_outline, size: 18, color: p.textSecondary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            [title, content]
                .where((e) => e.isNotEmpty)
                .map(translate)
                .join(': '),
            style: TextStyle(fontSize: 13, color: p.textSecondary),
          ),
        ),
        if (help != null)
          TextButton(onPressed: onHelp, child: Text(translate(help!))),
        if (btnText.isNotEmpty)
          OutlinedButton(
                  onPressed: onPressed, child: Text(translate(btnText)))
              .marginOnly(left: 8),
        if (onClose != null)
          IconButton(
            icon: Icon(Icons.close, size: 16, color: p.textSecondary),
            onPressed: onClose,
          ),
      ]),
    );
  }
}
