import 'package:bocom/config/abc_config/boc_logic.dart';
import 'package:bocom/config/app_config.dart';
import 'package:bocom/pages/component/password_keyboard_sheet.dart';
import 'package:bocom/pages/tabs/home/print/print_confim/print_confim_view.dart';
import 'package:bocom/pages/tabs/home/print/print_confim/print_export_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  testWidgets('新版确认页仍会校验邮箱并提交所选展示项', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 829);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(Get.reset);
    AppConfig.config.abcLogic = BocLogic();

    Map<String, dynamic>? submitted;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 750),
        builder: (_, __) => GetMaterialApp(
          builder: FlutterSmartDialog.init(),
          home: Scaffold(
            body: TextButton(
              onPressed: () => Get.to(
                () => PrintConfimPage(
                  exportParams: const {'pageNum': 1},
                  exportSubmitter: (params) async {
                    submitted = params;
                    return const PrintExportResult(email: '', code: '000000');
                  },
                ),
              ),
              child: const Text('去开立'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('去开立'));
    await tester.pumpAndSettle();

    final switches = find.byType(CupertinoSwitch);
    expect(switches, findsNWidgets(5));
    expect(
      tester
          .widgetList<CupertinoSwitch>(switches)
          .map((toggle) => toggle.value),
      [true, false, true, true, false],
    );
    final email = find.byType(TextField);
    expect(tester.widget<TextField>(email).textAlign, TextAlign.end);
    expect(tester.getBottomLeft(switches.last).dy,
        lessThan(tester.getTopLeft(email).dy));
    expect(tester.getBottomLeft(email).dy,
        lessThan(tester.getTopLeft(find.text('手续费')).dy));
    expect(find.text('免费'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('手续费')), findsOneWidget);

    final confirm = find.text('确认开立');
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.text('邮箱格式错误'), findsOneWidget);
    expect(submitted, isNull);
    await tester.tap(find.text('知道了'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(switches.last);
    await tester.tap(switches.last);
    await tester.pumpAndSettle();
    await tester.enterText(email, 'sample@example.invalid');
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(PasswordKeyboardSheet), findsOneWidget);

    for (var index = 0; index < 6; index++) {
      await tester.tap(find.bySemanticsLabel('安全键盘0'));
    }
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(submitted, {
      'pageNum': 1,
      'email': 'sample@example.invalid',
      'showType': '0,2,3,4',
    });
    expect(find.text('开立结果'), findsOneWidget);
  });
}
