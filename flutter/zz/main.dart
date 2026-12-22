import 'dart:async';
import 'dart:convert';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/common/widgets/peers_view.dart';
import 'package:flutter_hbb/generated_bridge.dart';
import 'package:flutter_hbb/mobile/pages/home_page.dart';
import 'package:flutter_hbb/mobile/widgets/liquid_glass.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:flutter_test/flutter_test.dart' show Fake;
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'es.dart';
import 'zz_defaults.dart';

final es = jsonDecode(esJson) as Map;
const colors = {'peer-card-color-418207936':'1d6fa5','peer-card-color-762114058':'c2570c','peer-card-color-847625190':'f2d34b','peer-card-color-122222222':'a3261b','peer-card-color-133333333':'6d3fa0','peer-card-color-111111111':'0f766e'};

class B extends Fake implements RustdeskImpl {
  @override
  String translate({required String name, required String locale, dynamic hint}) => es[name] ?? name;
  @override
  String mainGetAppNameSync({dynamic hint}) => 'JX Desk';
  @override
  String getLocalFlutterOption({required String k, dynamic hint}) => colors[k] ?? '';
  @override
  Future<String> mainGetMyId({dynamic hint}) async => '154872309';
  @override
  Future<String> mainGetTemporaryPassword({dynamic hint}) async => 'k7m3xp';
  @override
  Future<String> mainGetConnectStatus({dynamic hint}) async => '{"status_num":1,"video_conn_count":0}';
  @override
  bool mainIsInstalled({dynamic hint}) => true;
  @override
  bool mainIsInstalledDaemon({required bool prompt, dynamic hint}) => true;
  @override
  bool mainIsProcessTrusted({required bool prompt, dynamic hint}) => true;
  @override
  String mainUriPrefixSync({dynamic hint}) => 'jxdesk://';
  @override
  Future<bool> mainIsUsingPublicServer({dynamic hint}) async => false;
  @override
  dynamic noSuchMethod(Invocation i) {
    final d = defaults[i.memberName];
    if (d == null) { print('NO DEFAULT ${i.memberName}'); return null; }
    return d();
  }
}

const peersJson = [
  {'id': '418207936', 'username': 'jx', 'hostname': 'OFICINA-01', 'platform': 'Windows', 'alias': 'Oficina'},
  {'id': '305881624', 'username': 'estudio', 'hostname': 'mac-studio', 'platform': 'Mac OS', 'alias': 'Mac del estudio'},
  {'id': '762114058', 'username': 'root', 'hostname': 'ubuntu', 'platform': 'Linux', 'alias': 'Servidor'},
  {'id': '590336471', 'username': 'casa', 'hostname': 'LAPTOP', 'platform': 'Windows', 'alias': ''},
  {'id': '847625190', 'username': '', 'hostname': 'Galaxy Tab', 'platform': 'Android', 'alias': 'Tableta con nombre muy largo'},
  {'id': '100000000', 'username': 'u0', 'hostname': 'EQUIPO-0', 'platform': 'Windows', 'alias': 'Equipo 0'},
  {'id': '111111111', 'username': 'u1', 'hostname': 'EQUIPO-1', 'platform': 'Mac OS', 'alias': 'Equipo 1'},
  {'id': '122222222', 'username': 'u2', 'hostname': 'EQUIPO-2', 'platform': 'Linux', 'alias': 'Equipo 2'},
  {'id': '133333333', 'username': 'u3', 'hostname': 'EQUIPO-3', 'platform': 'Windows', 'alias': 'Equipo 3'},
  {'id': '144444444', 'username': 'u4', 'hostname': 'EQUIPO-4', 'platform': 'Android', 'alias': 'Equipo 4'},
  {'id': '155555555', 'username': 'u5', 'hostname': 'EQUIPO-5', 'platform': 'Windows', 'alias': 'Equipo 5'},
];

Element? find(bool Function(Widget) f, {int n = 0}) {
  final r = <Element>[];
  void v(Element e) { if (f(e.widget)) r.add(e); e.visitChildren(v); }
  WidgetsBinding.instance.rootElement!.visitChildren(v);
  return n < 0 ? (r.isEmpty ? null : r.last) : (r.length > n ? r[n] : null);
}
Future<void> wait(int ms) => Future.delayed(Duration(milliseconds: ms));
int ptr = 90;
Future<void> tapAt(Offset p) async {
  ptr++;
  final g = GestureBinding.instance;
  g.handlePointerEvent(PointerDownEvent(pointer: ptr, position: p));
  await wait(60);
  g.handlePointerEvent(PointerUpEvent(pointer: ptr, position: p));
}
Offset center(Element e) { final r = e.renderObject as RenderBox; return r.localToGlobal(r.size.center(Offset.zero)); }
Future<void> tapIcon(IconData i, {int n = 0}) async {
  final e = find((w) => w is Icon && w.icon == i, n: n);
  print('GLASS tap $i ${e != null}');
  if (e != null) await tapAt(center(e));
}
Future<void> scroll(double d) async {
  // The innermost vertical list is the last scrollable that can move.
  ScrollPosition? p;
  void v(Element e) {
    if (e is StatefulElement && e.state is ScrollableState) {
      final s = (e.state as ScrollableState).position;
      if (s.axis == Axis.vertical && s.hasContentDimensions && s.maxScrollExtent > 0) p = s;
    }
    e.visitChildren(v);
  }
  WidgetsBinding.instance.rootElement!.visitChildren(v);
  print('GLASS scroll ${p?.maxScrollExtent}');
  if (p != null) p!.jumpTo(d < 0 ? p!.maxScrollExtent : d);
}
Future<void> step(String n) async { await wait(1500); print('GLASS shot $n'); await wait(16000); }

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  platformFFI.setBindingForTesting(B());
  await initGlobalFFI();
  stateGlobal.isPortrait.value = true;
  final mode = ValueNotifier(ThemeMode.light);
  print('GLASS supported $supportsLiquidGlass');
  runApp(ValueListenableBuilder<ThemeMode>(valueListenable: mode, builder: (_, m, __) => GetMaterialApp(
    navigatorKey: globalKey, debugShowCheckedModeBanner: false, theme: MyTheme.lightTheme, darkTheme: MyTheme.darkTheme, themeMode: m,
    home: MultiProvider(providers: [
      ChangeNotifierProvider.value(value: gFFI.peerTabModel),
      ChangeNotifierProvider.value(value: gFFI.ffiModel),
      ChangeNotifierProvider.value(value: gFFI.serverModel),
      ChangeNotifierProvider.value(value: gFFI.chatModel),
    ], child: HomePage()))));
  await wait(4000);
  await platformFFI.tryHandle({'name': LoadEvent.recent, 'peers': jsonEncode(peersJson)});
  await wait(800);
  await platformFFI.tryHandle({'name': 'callback_query_onlines', 'onlines': '418207936,305881624,762114058,122222222,133333333', 'offlines': '590336471,847625190'});
  for (final t in ['light', 'dark']) {
    mode.value = t == 'light' ? ThemeMode.light : ThemeMode.dark;
    await step('${t}_home');
    await scroll(60);
    await step('${t}_scroll');
    await tapIcon(Icons.more_vert, n: 2);
    await step('${t}_menu');
    await tapAt(const Offset(5, 120));
    await wait(500);
    await tapIcon(Icons.settings, n: -1);
    await wait(800);
    await scroll(150);
    await step('${t}_settings');
    await tapIcon(Icons.connected_tv, n: -1);
    await wait(800);
    await platformFFI.tryHandle({'name': LoadEvent.recent, 'peers': jsonEncode(peersJson)});
  }
  print('GLASS done');
}
