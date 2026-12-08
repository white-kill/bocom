import 'package:bocom/pages/component/indicator_loading.dart';
import 'package:bocom/pages/component/password_keyboard_sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:wb_base_widget/extension/string_extension.dart';
import 'package:wb_base_widget/state_widget/state_less_widget.dart';
import 'package:wb_base_widget/text_widget/bank_text.dart';

import '../print_result/print_result_view.dart';
import 'print_confim_logic.dart';
import 'print_confim_state.dart';
import 'print_export_repository.dart';

// 开立交易明细确认页，导航栏由 BaseStateless 绘制，表单使用 Flutter 组件。
class PrintConfimPage extends BaseStateless {
  PrintConfimPage({
    super.key,
    required Map<String, dynamic> exportParams,
    PrintExportSubmitter? exportSubmitter,
  })  : logic = Get.put(
          PrintConfimLogic(
            exportParams: exportParams,
            exportSubmitter: exportSubmitter,
          ),
        ),
        super(title: '开立交易明细');

  static const _pageColor = Color(0xFFF7F7F7);
  static const _textColor = Color(0xFF333333);
  static const _accentColor = Color(0xFF016AE9);

  final PrintConfimLogic logic;
  PrintConfimState get state => logic.state;

  @override
  Color get navColor => _pageColor;

  @override
  Color get background => _pageColor;

  @override
  Widget get titleWidget => BaseText(
        text: title!,
        fontSize: 17,
        fontWeight: FontWeight.w500,
      );

  @override
  double get lefItemWidth => 58.w;

  @override
  Widget get leftItem => Builder(
        builder: (context) => IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Image.asset(
            'assets/images/nav_back_light_white.png',
            width: 29.5.w,
            height: 29.5.w,
          ),
        ),
      );

  @override
  List<Widget>? get rightAction => const [];

  @override
  Widget initBody(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        15.w,
        2.w,
        15.w,
        MediaQuery.paddingOf(context).bottom + 16.w,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        _formCard([
          _switchRow('展示我的完整账号/卡号', logic.showFullAccount),
          _switchRow('展示我的证件类型、号码', logic.showCertificate),
          _switchRow('展示交易地点', logic.showLocation),
          _switchRow('展示账户余额', logic.showBalance),
          _switchRow('展示对方账户信息', logic.showOppositeAccount),
        ]),
        SizedBox(height: 12.w),
        _formCard([
          _emailRow(),
          _formRow(
            Semantics(
              container: true,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BaseText(text: '手续费', fontSize: 15, color: _textColor),
                  BaseText(text: '免费', fontSize: 15, color: _textColor),
                ],
              ),
            ),
          ),
        ]),
        SizedBox(height: 11.w),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _tips(),
              SizedBox(height: 14.w),
              _submitButton(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _formCard(List<Widget> rows) => DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(11.w),
        ),
        child: Column(
          children: [
            for (var index = 0; index < rows.length; index++) ...[
              if (index > 0)
                Divider(
                  height: 0.5.w,
                  thickness: 0.5.w,
                  indent: 15.w,
                  color: const Color(0xFFEBEBEB),
                ),
              rows[index],
            ],
          ],
        ),
      );

  Widget _formRow(Widget child, {double rightPadding = 15}) => Container(
        constraints: BoxConstraints(minHeight: 45.5.w),
        alignment: Alignment.center,
        padding: EdgeInsets.only(left: 15.w, right: rightPadding.w),
        child: child,
      );

  Widget _emailRow() => _formRow(
        Row(
          children: [
            const ExcludeSemantics(
              child: BaseText(text: '电子邮箱', fontSize: 15, color: _textColor),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Semantics(
                label: '电子邮箱',
                child: TextField(
                  controller: state.emailController,
                  textAlign: TextAlign.end,
                  keyboardType: TextInputType.emailAddress,
                  inputFormatters: [
                    FilteringTextInputFormatter.deny(RegExp(r'\s')),
                  ],
                  style: TextStyle(fontSize: 15.sp, color: _textColor),
                  decoration: InputDecoration(
                    hintText: '请输入',
                    hintStyle: TextStyle(
                      fontSize: 15.sp,
                      color: const Color(0xFFC7CDD6),
                    ),
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _switchRow(String label, RxBool value) => _formRow(
        MergeSemantics(
          child: Row(
            children: [
              Expanded(
                child: BaseText(text: label, fontSize: 15, color: _textColor),
              ),
              SizedBox(width: 8.w),
              SizedBox(
                width: 51.w,
                height: 36.w,
                child: FittedBox(
                  child: Obx(
                    () => CupertinoSwitch(
                      value: value.value,
                      activeTrackColor: _accentColor,
                      inactiveTrackColor: Colors.white,
                      trackOutlineColor: WidgetStateProperty.resolveWith(
                        (states) => states.contains(WidgetState.selected)
                            ? Colors.transparent
                            : const Color(0xFFD5D5D5),
                      ),
                      trackOutlineWidth: const WidgetStatePropertyAll(1),
                      onChanged: (isOn) => value.value = isOn,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        rightPadding: 12,
      );

  Widget _tips() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BaseText(
            text: '温馨提示：',
            fontSize: 13.5,
            color: Color(0xFF8D99A8),
            fontWeight: FontWeight.w500,
          ),
          SizedBox(height: 10.w),
          _tipText(
            '1. 出于信息安全考虑，您所申请开立的交易明细清单将发送至您填写的邮箱地址，请确保邮箱地址正确。',
          ),
          SizedBox(height: 6.w),
          _tipText(
            '2. 请您妥善保管所开立的交易明细清单，且不得对文本中的信息进行任何编辑和篡改，如因您保管不善导致文本中的信息泄露，或您自行对交易明细清单中的信息进行编辑或篡改，银行不承担责任，因银行存在过错依法应由银行承担的责任除外。',
          ),
          SizedBox(height: 6.w),
          _tipText('3. 若选择展示对方信息，请在打印时选择横向打印。'),
        ],
      );

  Widget _tipText(String text) => BaseText(
        text: text,
        fontSize: 12,
        height: 1.5,
        maxLines: 100,
        color: const Color(0xFF8D99A8),
      );

  Widget _submitButton(BuildContext context) => Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (logic.submitting.value) return;
            FocusScope.of(context).unfocus();
            if (!logic.isEmailValid) {
              _showEmailErrorSheet(context);
              return;
            }
            PasswordKeyboardSheet.show(
              context,
              onCompleted: () async {
                try {
                  final result = await BocomLoading.run<PrintExportResult>(
                    context,
                    logic.submit,
                  );
                  Get.to(
                    () => PrintResultPage(
                      email: result.email.isEmpty
                          ? state.emailController.text.trim()
                          : result.email,
                      code: result.code,
                    ),
                  );
                } catch (_) {
                  '申请提交失败，请稍后重试'.showToast;
                }
              },
            );
          },
          child: Container(
            height: 44.w,
            decoration: BoxDecoration(
              color: _accentColor,
              borderRadius: BorderRadius.circular(8.w),
            ),
            alignment: Alignment.center,
            child: const BaseText(
              text: '确认开立',
              fontSize: 18,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );

  Future<void> _showEmailErrorSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.46),
      builder: (context) {
        final bottom = MediaQuery.paddingOf(context).bottom;
        return Container(
          height: 200.w + bottom,
          width: 1.sw,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(14.w)),
          ),
          child: Column(
            children: [
              SizedBox(height: 60.w),
              const BaseText(
                text: '邮箱格式错误',
                fontSize: 18,
                color: Color(0xFF111111),
                fontWeight: FontWeight.w500,
              ),
              const Spacer(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  height: 45.w,
                  margin: EdgeInsets.symmetric(horizontal: 15.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0075F6),
                    borderRadius: BorderRadius.circular(8.w),
                  ),
                  alignment: Alignment.center,
                  child: const BaseText(
                    text: '知道了',
                    fontSize: 17,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(height: bottom + 18.w),
            ],
          ),
        );
      },
    );
  }
}
