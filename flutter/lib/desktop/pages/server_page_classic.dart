part of 'server_page.dart';

const _kClassicAccept = Color(0xFF2E7D32);
const _kClassicDismiss = Color(0xFFC42B1C);

BoxDecoration _classicCard(BuildContext context) {
  final palette = ClassicPalette.of(context);
  return BoxDecoration(
    color: palette.card,
    borderRadius: BorderRadius.circular(ClassicTheme.cardRadius),
    border: Border.all(color: palette.border),
  );
}

extension _ClassicCmHeader on _CmHeaderState {
  /// The caller fills the top while asking for access, and shrinks to one row
  /// once connected, when the panel below holds more buttons.
  Widget _buildClassic(BuildContext context) {
    final palette = ClassicPalette.of(context);
    final compact = client.authorized;
    final align = compact ? TextAlign.start : TextAlign.center;
    final secondary = TextStyle(fontSize: 13, color: palette.textSecondary);
    final kind = client.portForward.isNotEmpty
        ? 'Port Forward: ${client.portForward}'
        : switch (client.type_()) {
            ClientType.terminal => translate('Terminal'),
            ClientType.file => translate('Transfer file'),
            ClientType.camera => translate('View camera'),
            _ => null,
          };
    line(String text, TextStyle style, {int maxLines = 1}) => Text(
          text,
          style: style,
          textAlign: align,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
        );

    final details = Column(
      crossAxisAlignment:
          compact ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Tooltip(
          message: client.name,
          child: line(
              client.name,
              TextStyle(
                  fontSize: compact ? 15 : 18,
                  fontWeight: FontWeight.w600,
                  color: palette.text)),
        ),
        // Shrunk rather than cut: the ID is what tells callers apart.
        FittedBox(
            fit: BoxFit.scaleDown, child: Text(client.peerId, style: secondary)),
        if (kind != null) line(kind, secondary),
        if (!compact)
          line('${translate("Request access to your device")}...',
                  TextStyle(fontSize: 14, color: palette.text),
                  maxLines: 2)
              .marginOnly(top: 8)
        else if (client.disconnected)
          line(translate('Disconnected'), secondary)
        else
          Obx(() => line(
              '${translate("Connected")}  '
              '${formatDurationToTime(Duration(seconds: _time.value))}',
              secondary)),
      ],
    );
    final showSidePage = client.authorized &&
        (client.type_() == ClientType.remote ||
            client.type_() == ClientType.file ||
            client.type_() == ClientType.camera);
    return Container(
      width: double.infinity,
      decoration: _classicCard(context),
      margin: const EdgeInsets.all(5),
      padding: EdgeInsets.all(compact ? 10 : 14),
      child: compact
          ? Row(
              children: [
                _buildClassicAvatar(44).marginOnly(right: 10),
                Expanded(child: details),
                if (showSidePage)
                  IconButton(
                    onPressed: () => checkClickTime(client.id, () {
                      if (client.type_() == ClientType.file) {
                        gFFI.chatModel.toggleCMFilePage();
                      } else {
                        gFFI.chatModel.toggleCMChatPage(
                            MessageKey(client.peerId, client.id));
                      }
                    }),
                    icon: Icon(
                      client.type_() == ClientType.file
                          ? Icons.folder_outlined
                          : Icons.chat_bubble_outline,
                      color: palette.text,
                    ),
                    splashRadius: kDesktopIconButtonSplashRadius,
                  ),
              ],
            )
          : Column(
              children: [
                _buildClassicAvatar(56).marginOnly(bottom: 8),
                details,
              ],
            ),
    );
  }

  Widget _buildClassicAvatar(double size) {
    final initial = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: str2color(client.name),
        borderRadius: BorderRadius.circular(ClassicTheme.cardRadius),
      ),
      child: Text(
        client.name.isNotEmpty ? client.name[0] : '?',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: Colors.white,
          fontSize: size * 0.5,
        ),
      ),
    );
    return buildAvatarWidget(
          avatar: client.avatar,
          size: size,
          borderRadius: ClassicTheme.cardRadius,
          fallback: initial,
        ) ??
        initial;
  }
}

Widget _buildClassicPermissionIcon(BuildContext context, bool enabled,
    IconData iconData, VoidCallback? onTap, String tooltipText) {
  final palette = ClassicPalette.of(context);
  final accent = ClassicTheme.accent;
  final color = enabled ? accent : Colors.transparent;
  return Tooltip(
    message: "$tooltipText: ${enabled ? "ON" : "OFF"}",
    waitDuration: Duration.zero,
    child: Opacity(
      opacity: onTap == null ? 0.6 : 1,
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ClassicTheme.radius),
          side: BorderSide(color: enabled ? accent : palette.textTertiary),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Icon(
            ClassicIcons.of(iconData),
            color: enabled ? ClassicTheme.onAccent(accent) : palette.textTertiary,
          ),
        ),
      ),
    ),
  );
}

extension _ClassicCmControlPanel on _CmControlPanel {
  Widget _buildClassicUnAuthorized(BuildContext context) {
    final model = Provider.of<ServerModel>(context);
    final showElevation = bind.cmCanElevate() &&
        model.showElevation &&
        client.type_() == ClientType.remote &&
        bind.mainGetBuildinOption(
                key: kOptionHideElevateButtonInAcceptWindow) !=
            'Y';
    final showAccept = model.approveMode != 'password';
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (showElevation && showAccept)
          buildButton(context, color: _kClassicAccept, onClick: () {
            handleAccept(context);
            handleElevate(context);
            windowManager.minimize();
          },
              text: 'Accept and Elevate',
              icon: const Icon(Icons.security_rounded, size: 14),
              textColor: Colors.white,
              tooltip: 'accept_and_elevate_btn_tooltip'),
        Row(
          children: [
            if (showAccept)
              Expanded(
                child: buildButton(context, color: _kClassicAccept,
                    onClick: () {
                  handleAccept(context);
                  windowManager.minimize();
                },
                    text: 'Accept',
                    icon: const Icon(Icons.check_rounded, size: 16),
                    textColor: Colors.white),
              ),
            Expanded(
              child: buildButton(context,
                  color: _kClassicDismiss,
                  onClick: handleDisconnect,
                  text: 'Dismiss',
                  icon: const Icon(Icons.close_rounded, size: 16),
                  textColor: Colors.white),
            ),
          ],
        ),
      ],
    ).marginOnly(bottom: buttonBottomMargin);
  }

  Widget _buildClassicButton(BuildContext context,
      {required Color? color,
      required GestureTapCallback? onClick,
      required Widget? icon,
      required String text,
      required String? tooltip,
      required GestureTapDownCallback? onTapDown}) {
    final palette = ClassicPalette.of(context);
    final Color background;
    if (color == _kClassicAccept || text == 'Accept') {
      background = _kClassicAccept;
    } else if (color == _kClassicDismiss ||
        color == Colors.red ||
        color == Colors.redAccent) {
      background = _kClassicDismiss;
    } else if (color == MyTheme.accent) {
      background = ClassicTheme.accent;
    } else {
      background = palette.preview;
    }
    final foreground = ClassicTheme.onAccent(background);
    final button = SizedBox(
      height: 32,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(ClassicTheme.radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            if (onClick == null) return;
            checkClickTime(client.id, onClick);
          },
          onTapDown: (details) {
            if (onTapDown == null) return;
            checkClickTime(client.id, () => onTapDown(details));
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null)
                IconTheme(
                  data: IconThemeData(color: foreground),
                  child: icon is Icon
                      ? Icon(icon.icon, size: icon.size)
                      : icon,
                ).marginOnly(right: 5),
              Flexible(
                child: Text(
                  translate(text),
                  style: TextStyle(
                      color: foreground,
                      fontSize: 14,
                      fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return (tooltip == null
            ? button
            : Tooltip(message: translate(tooltip), child: button))
        .marginAll(4);
  }
}
