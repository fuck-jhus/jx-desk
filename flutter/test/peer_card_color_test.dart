import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/widgets/brand.dart';
import 'package:flutter_hbb/common/widgets/peer_card.dart';
import 'package:flutter_hbb/generated_bridge.dart';
import 'package:flutter_hbb/models/peer_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Bridge extends Fake implements RustdeskImpl {
  final options = <String, String>{};

  @override
  String translate(
          {required String name, required String locale, dynamic hint}) =>
      name;
  @override
  String mainGetLocalOption({required String key, dynamic hint}) => '';
  @override
  String mainGetBuildinOption({required String key, dynamic hint}) => '';
  @override
  bool isDisableAb({dynamic hint}) => true;
  @override
  bool isDisableGroupPanel({dynamic hint}) => true;
  @override
  bool mainIsOptionFixed({required String key, dynamic hint}) => false;
  @override
  String getLocalFlutterOption({required String k, dynamic hint}) =>
      options[k] ?? '';
  @override
  Future<void> setLocalFlutterOption(
      {required String k, required String v, dynamic hint}) async {
    options[k] = v;
  }
}

void main() {
  testWidgets('a picked color changes only that card and can be reset',
      (tester) async {
    isTest = true;
    final bridge = _Bridge();
    platformFFI.setBindingForTesting(bridge);
    await initGlobalFFI();
    stateGlobal.isPortrait.value = false;
    Peer peer(String id) => Peer.fromJson(
        {'id': id, 'hostname': 'host-$id', 'platform': 'Windows'});
    await tester.pumpWidget(MaterialApp(
      navigatorKey: globalKey,
      theme: MyTheme.lightTheme,
      home: ChangeNotifierProvider.value(
        value: gFFI.peerTabModel,
        child: Scaffold(
          body: Row(children: [
            for (final id in ['111', '222'])
              SizedBox(
                  width: 220,
                  height: 168,
                  child: RecentPeerCard(peer: peer(id))),
          ]),
        ),
      ),
    ));
    List<Color?> colors() => tester
        .widgetList<PeerBackdrop>(find.byType(PeerBackdrop))
        .map((backdrop) => backdrop.color)
        .toList();
    expect(colors(), [null, null]);

    peerCardColorDialog('111');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('#1D6FA5'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('#1D6FA5'), findsNothing);
    expect(colors(), [const Color(0xFF1D6FA5), null]);
    expect(bridge.options, {'peer-card-color-111': '1d6fa5'});

    peerCardColorDialog('111');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('HSV Color'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Default').hitTestable(), findsNothing);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(colors(), [const Color(0xFF1D6FA5), null]);

    peerCardColorDialog('111');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Default'));
    await tester.pumpAndSettle();
    expect(colors(), [null, null]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
