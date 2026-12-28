part of 'connection_page.dart';

/// Classic layout: address bar on top, this desk and the devices below.
extension _ClassicConnectionPage on _ConnectionPageState {
  Widget _buildClassic(BuildContext context) {
    final p = ClassicPalette.of(context);
    final isOutgoingOnly = bind.isOutgoingOnly();
    return Column(
      children: [
        _buildClassicAddressBar(context, p),
        Divider(height: 1, thickness: 1, color: p.border),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!isOutgoingOnly) const ClassicDeskPanel(),
              if (widget.classicNotice != null) widget.classicNotice!,
              const SizedBox(height: 16),
              Expanded(child: PeerTabPage()),
            ],
          ).paddingOnly(left: 16, top: 16, right: 16),
        ),
        if (!isOutgoingOnly) Divider(height: 1, thickness: 1, color: p.border),
        if (!isOutgoingOnly) OnlineStatusWidget(),
      ],
    );
  }

  Widget _buildClassicAddressBar(BuildContext context, ClassicPalette p) {
    return Container(
      color: p.bar,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      child: Row(
        children: [
          Expanded(child: _buildClassicIdField(p)),
          const SizedBox(width: 8),
          SizedBox(
            height: 36,
            child: ElevatedButton(
              onPressed: () => onConnect(),
              child: Text(translate('Connect')),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: translate('Transfer file'),
            splashRadius: 18,
            icon: Icon(Icons.folder_outlined, size: 20, color: p.textSecondary),
            onPressed: () => onConnect(isFileTransfer: true),
          ),
          Builder(
            builder: (context) => IconButton(
              tooltip: translate('More'),
              splashRadius: 18,
              icon: Icon(Icons.more_horiz, size: 20, color: p.textSecondary),
              onPressed: () => _showClassicConnectMenu(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassicIdField(ClassicPalette p) {
    return LayoutBuilder(
      builder: (context, constraints) => RawAutocomplete<Peer>(
        focusNode: _idFocusNode,
        textEditingController: _idEditingController,
        displayStringForOption: (peer) => formatID(peer.id),
        optionsBuilder: (value) {
          if (value.text.isEmpty) {
            _autocompleteOpts = const Iterable<Peer>.empty();
          } else if (_allPeersLoader.peers.isEmpty &&
              !_allPeersLoader.isPeersLoaded) {
            // One placeholder keeps the popup open while the peers load.
            _autocompleteOpts = [Peer.loading()];
          } else {
            final compact = value.text.replaceAll(' ', '');
            final query = (int.tryParse(compact) != null ? compact : value.text)
                .toLowerCase();
            _autocompleteOpts = _allPeersLoader.peers
                .where((peer) => [
                      peer.id,
                      peer.username,
                      peer.hostname,
                      peer.alias
                    ].any((e) => e.toLowerCase().contains(query)))
                .toList();
            _allPeersLoader.queryOnlines(_autocompleteOpts);
          }
          return _autocompleteOpts;
        },
        fieldViewBuilder: (context, controller, focusNode, _) {
          updateTextAndPreserveSelection(controller, _idController.text);
          return Obx(() => TextField(
                autocorrect: false,
                enableSuggestions: false,
                keyboardType: TextInputType.visiblePassword,
                focusNode: focusNode,
                controller: controller,
                maxLines: 1,
                style: TextStyle(fontSize: 15, color: p.text),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: _idInputFocused.value
                      ? null
                      : translate('Enter Remote ID'),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                inputFormatters: [IDTextInputFormatter()],
                onChanged: (v) => _idController.id = v,
                onSubmitted: (_) => onConnect(),
              ).workaroundFreezeLinuxMint());
        },
        onSelected: (peer) {
          _idController.id = peer.id;
          _idFocusNode.unfocus();
        },
        optionsViewBuilder: (context, onSelected, _) => Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 6,
            color: p.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(ClassicTheme.radius),
              side: BorderSide(color: p.border),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: 200, maxWidth: min(constraints.maxWidth, 420)),
              child: _allPeersLoader.peers.isEmpty &&
                      !_allPeersLoader.isPeersLoaded
                  ? const SizedBox(
                      height: 80,
                      child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2)))
                  : ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      children: _autocompleteOpts
                          .map((peer) => AutocompletePeerTile(
                              onSelect: () => onSelected(peer), peer: peer))
                          .toList(),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  void _showClassicConnectMenu(BuildContext context) {
    final box = context.findRenderObject() as RenderBox;
    final pos = box.localToGlobal(box.size.bottomLeft(Offset.zero));
    MenuEntryButton<String> action(String title, VoidCallback proc) =>
        MenuEntryButton<String>(
          childBuilder: (style) => Text(translate(title), style: style),
          proc: proc,
          padding: EdgeInsets.symmetric(horizontal: kDesktopMenuPadding.left),
          dismissOnClicked: true,
        );
    final entries = <MenuEntryBase<String>>[
      action('Transfer file', () => onConnect(isFileTransfer: true)),
      if (!isViewCameraMenuHidden())
        action('View camera', () => onConnect(isViewCamera: true)),
      if (!isTerminalMenuHidden())
        action('${translate('Terminal')} (beta)',
            () => onConnect(isTerminal: true)),
      if (!isTcpTunnelingMenuHidden())
        action('TCP tunneling', () => onConnect(isTcpTunneling: true)),
      MenuEntryDivider<String>(),
      _requestApprovalMenu(context),
    ];
    mod_menu.showMenu(
      context: context,
      position: RelativeRect.fromLTRB(pos.dx, pos.dy, pos.dx, pos.dy),
      items: entries
          .expand((e) => e.build(
              context,
              const MenuConfig(
                  commonColor: CustomPopupMenuTheme.commonColor,
                  height: CustomPopupMenuTheme.height,
                  dividerHeight: CustomPopupMenuTheme.dividerHeight)))
          .toList(),
      elevation: 8,
    );
  }
}
