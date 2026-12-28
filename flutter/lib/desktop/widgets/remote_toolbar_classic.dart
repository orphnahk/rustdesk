part of 'remote_toolbar.dart';

const double _kDockedToolbarHeight =
    _ToolbarTheme.buttonSize + _ToolbarTheme.buttonVMargin * 2;

/// Lays the remote canvas out below the docked toolbar of the classic layout.
/// Fullscreen, a hidden toolbar and the original layout reserve nothing.
class DockedToolbarInset extends StatelessWidget {
  final FFI ffi;
  final ToolbarState state;
  final Widget child;

  const DockedToolbarInset({
    Key? key,
    required this.ffi,
    required this.state,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final canvasModel = ffi.canvasModel;
      canvasModel.windowedToolbarHeight =
          ClassicTheme.enabled && state.hide.isFalse
              ? _kDockedToolbarHeight
              : 0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: canvasModel.dockedToolbarHeight,
            color: ClassicPalette.of(context).bar,
          ),
          Expanded(child: child),
        ],
      );
    });
  }
}

extension _ClassicRemoteToolbar on _RemoteToolbarState {
  Widget _buildDockedToolbar(BuildContext context) {
    final palette = ClassicPalette.of(context);
    final spacer = SizedBox(width: _ToolbarTheme.buttonHMargin * 2);
    final divider = Container(
      width: 1,
      height: 20,
      color: palette.border,
    ).marginSymmetric(horizontal: 6);

    monitorSwitchAllowed() {
      final privacyModeState = PrivacyModeState.find(widget.id);
      return (privacyModeState.isEmpty ||
              allowDisplaySwitchInPrivacyMode(pi, privacyModeState.value)) &&
          pi.displaysCount.value > 1;
    }

    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        height: _kDockedToolbarHeight,
        child: Material(
          color: palette.bar,
          shape: Border(bottom: BorderSide(color: palette.border)),
          child: Theme(
            data: themeData(),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        spacer,
                        _ChatMenu(id: widget.id, ffi: widget.ffi),
                        if (!isWeb)
                          _VoiceCallMenu(id: widget.id, ffi: widget.ffi),
                        _ControlMenu(
                            id: widget.id,
                            ffi: widget.ffi,
                            state: widget.state),
                        if (bind.mainGetBuildinOption(
                                key: kOptionHideToolbarDisplaySettings) !=
                            'Y')
                          _DisplayMenu(
                            id: widget.id,
                            ffi: widget.ffi,
                            state: widget.state,
                            setFullscreen: _setFullscreen,
                          ),
                        // Do not show keyboard for camera connection type.
                        if (widget.ffi.connType == ConnType.defaultConn &&
                            bind.mainGetBuildinOption(
                                    key: kOptionHideToolbarKeyboardSettings) !=
                                'Y')
                          _KeyboardMenu(id: widget.id, ffi: widget.ffi),
                        if (!isWeb) const _RecordMenu(),
                        if (!isWebDesktop) _MobileActionMenu(ffi: widget.ffi),
                        Obx(() => monitorSwitchAllowed()
                            ? Row(children: [
                                divider,
                                if (mainGetLocalBoolOptionSync(
                                    kOptionAllowMonitorSwitchMainToolbar))
                                  _MainMonitorSwitchButton(
                                      id: widget.id, ffi: widget.ffi),
                                _MonitorMenu(
                                    id: widget.id,
                                    ffi: widget.ffi,
                                    edge: _ToolbarEdge.top,
                                    setRemoteState: widget.setRemoteState),
                              ])
                            : const Offstage()),
                      ],
                    ),
                  ),
                ),
                _IconMenuButton(
                  icon: Icon(Icons.fullscreen, size: 24, color: palette.text),
                  tooltip: 'Fullscreen',
                  onPressed: () => _setFullscreen(true),
                  color: _ToolbarTheme.blueColor,
                  hoverColor: _ToolbarTheme.hoverBlueColor,
                ),
                _CloseMenu(id: widget.id, ffi: widget.ffi),
                spacer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
