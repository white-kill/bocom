import 'dart:async';

import 'package:bocom/config/abc_config/boc_logic.dart';
import 'package:bocom/config/app_config.dart';
import 'package:bocom/pages/tabs/home/print/print_confim/print_export_repository.dart';
import 'package:bocom/pages/tabs/home/print/print_record/print_record_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

void main() {
  Future<void> openRecords(
      WidgetTester tester, PrintRecordPageLoader loader) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 829);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(Get.reset);
    AppConfig.config.abcLogic = BocLogic();

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 750),
        builder: (_, __) => GetMaterialApp(
          builder: (_, child) => RefreshConfiguration(child: child!),
          home: Scaffold(
            body: TextButton(
              onPressed: () =>
                  Get.to(() => PrintRecordPage(pageLoader: loader)),
              child: const Text('打开申请记录'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开申请记录'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('成功记录显示印章，重发按钮打开该记录的邮箱', (tester) async {
    const email = 'sample@example.invalid';
    final sent = PrintExportRecord.fromJson({
      'id': 1,
      'status': '发送成功',
      'createTime': '2026-01-02 09:30:00',
      'email': email,
      'code': '******',
    });
    final pending = PrintExportRecord.fromJson({
      'id': 2,
      'status': '处理中',
      'email': 'pending@example.invalid',
    });
    await openRecords(
      tester,
      (_, __) async => PrintRecordPageData(
        records: [sent, pending],
        total: 2,
        pages: 1,
      ),
    );

    final card = find.byKey(const Key('print-record-1'));
    final resend = find.byKey(const Key('print-record-resend-1'));
    expect(find.bySemanticsLabel('发送成功'), findsOneWidget);
    expect(tester.getSize(resend).width, tester.getSize(card).width - 30);
    expect(find.text('******'), findsOneWidget);
    expect(find.text('处理中'), findsOneWidget);
    expect(find.byKey(const Key('print-record-resend-2')), findsNothing);

    await tester.tapAt(tester.getTopLeft(resend) + const Offset(10, 20));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('print-resend-email')), findsOneWidget);
    expect(find.text(email), findsOneWidget);
  });

  testWidgets('请求期间显示加载状态，错误可重试为空列表', (tester) async {
    final initialLoad = Completer<PrintRecordPageData>();
    var attempts = 0;
    await openRecords(tester, (_, __) async {
      if (attempts++ == 0) return initialLoad.future;
      return const PrintRecordPageData(records: [], total: 0, pages: 0);
    });

    expect(find.byKey(const Key('print-record-loading')), findsOneWidget);
    expect(find.text('暂无申请记录'), findsNothing);
    initialLoad.completeError(StateError('offline fixture'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('加载失败，点击重试'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(attempts, 2);
    expect(find.text('暂无申请记录'), findsOneWidget);
    expect(find.bySemanticsLabel('发送成功'), findsNothing);
  });
}
