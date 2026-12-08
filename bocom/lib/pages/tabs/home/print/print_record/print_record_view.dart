import 'package:bocom/pages/component/indicator_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:wb_base_widget/extension/widget_extension.dart';
import 'package:wb_base_widget/state_widget/state_less_widget.dart';
import 'package:wb_base_widget/text_widget/bank_text.dart';

import '../print_confim/print_export_repository.dart';
import 'print_record_logic.dart';
import 'print_record_state.dart';
import 'print_resend_view.dart';

// 申请记录页，导航栏由 BaseStateless 绘制，列表按接口数据生成。
class PrintRecordPage extends BaseStateless {
  PrintRecordPage({
    super.key,
    PrintRecordPageLoader? pageLoader,
  })  : logic = Get.put(PrintRecordLogic(pageLoader: pageLoader)),
        super(title: '申请记录');

  static const _pageColor = Color(0xFFF7F7F7);

  final PrintRecordLogic logic;
  PrintRecordState get state => logic.state;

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
    return Column(
      children: [
        Container(
          key: const Key('print-record-year-tip'),
          constraints: BoxConstraints(minHeight: 42.w),
          margin: EdgeInsets.fromLTRB(15.w, 28.w, 15.w, 0),
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 8.w),
          decoration: BoxDecoration(
            color: const Color(0xFFFFEFE7),
            borderRadius: BorderRadius.circular(11.w),
          ),
          child: const BaseText(
            text: '以下是近一年您的开立申请记录。',
            fontSize: 14,
            color: Color(0xFFBA7738),
          ),
        ),
        Expanded(
          child: Obx(() {
            if (logic.loading.value && logic.records.isEmpty) {
              return const Center(
                child: BocomArcLoadingIndicator(
                  key: Key('print-record-loading'),
                ),
              );
            }
            if (logic.loadFailed.value && logic.records.isEmpty) {
              return _LoadFailed(onRetry: logic.loadRecords);
            }
            return RefreshConfiguration.copyAncestor(
              context: context,
              hideFooterWhenNotFull: false,
              child: SmartRefresher(
                key: const Key('print-record-refresher'),
                controller: state.refreshController,
                enablePullDown: true,
                enablePullUp: logic.records.isNotEmpty,
                header: _refreshHeader(),
                footer: _loadFooter(),
                onRefresh: () => logic.refreshRecords(state.refreshController),
                onLoading: () => logic.loadMoreRecords(state.refreshController),
                child: logic.records.isEmpty
                    ? const _EmptyRecords()
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(15.w, 12.w, 15.w, 24.w),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: logic.records.length,
                        separatorBuilder: (_, __) => SizedBox(height: 12.w),
                        itemBuilder: (_, index) =>
                            _PrintRecordCard(record: logic.records[index]),
                      ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _refreshHeader() => CustomHeader(
        height: 40.w,
        builder: (_, __) => Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              BocomArcLoadingIndicator(dimension: 16.w, strokeWidth: 2.4.w),
              SizedBox(width: 8.w),
              const BaseText(
                text: '刷新中...',
                fontSize: 14,
                color: Color(0xFF555555),
              ),
            ],
          ),
        ).marginOnly(bottom: 10.w),
      );

  Widget _loadFooter() => CustomFooter(
        height: 60.w,
        builder: (_, mode) {
          if (mode == LoadStatus.noMore) {
            return const Center(
              child: BaseText(
                text: '—没有更多了—',
                fontSize: 14,
                color: Color(0xFF999999),
              ),
            );
          }
          if (mode == LoadStatus.failed) {
            return const Center(
              child: BaseText(
                text: '加载失败，点击重试',
                fontSize: 14,
                color: Color(0xFF999999),
              ),
            );
          }
          return Center(
            child: Image(
              image: 'global_loading'.gif,
              width: 60.w,
              height: 30.w,
              fit: BoxFit.contain,
            ),
          );
        },
      );
}

class _PrintRecordCard extends StatelessWidget {
  const _PrintRecordCard({required this.record});

  final PrintExportRecord record;

  @override
  Widget build(BuildContext context) {
    final detail = record.detail;
    final email = detail.email;
    final createTime =
        record.createTime.isNotEmpty ? record.createTime : detail.createTime;
    final code = detail.code;
    final status = record.status.isNotEmpty ? record.status : detail.status;
    return Container(
      key: Key('print-record-${record.id}'),
      padding: EdgeInsets.fromLTRB(15.w, 4.w, 15.w, 22.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            constraints: BoxConstraints(minHeight: 45.w),
            padding: EdgeInsets.only(right: 4.w),
            child: Row(
              children: [
                const Expanded(
                  child: BaseText(
                    text: '交易明细清单',
                    fontSize: 17,
                    color: Color(0xFF111111),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (status == '发送成功')
                  Image.asset(
                    'assets/images/ic_print_record_sent.png',
                    width: 54.w,
                    height: 45.w,
                    fit: BoxFit.contain,
                    semanticLabel: status,
                  )
                else
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F6FF),
                      borderRadius: BorderRadius.circular(4.w),
                    ),
                    child: BaseText(
                      text: status.isEmpty ? '处理中' : status,
                      fontSize: 12,
                      color: const Color(0xFF0075E9),
                    ),
                  ),
              ],
            ),
          ),
          const _RecordRow(label: '开立渠道', value: '手机银行'),
          const _RecordRow(label: '证明类型', value: '电子版'),
          if (email.isNotEmpty) _RecordRow(label: '电子邮箱', value: email),
          if (createTime.isNotEmpty)
            _RecordRow(label: '申请日期', value: createTime),
          if (code.isNotEmpty)
            _RecordRow(
                label: '密码', value: code, valueColor: const Color(0xFFC88B43)),
          if (status == '发送成功' && email.isNotEmpty) ...[
            SizedBox(height: 17.w),
            TextButton(
              key: Key('print-record-resend-${record.id}'),
              onPressed: () => Get.to(() => PrintResendPage(record: record)),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFE6F0FC),
                foregroundColor: const Color(0xFF2074B4),
                minimumSize: Size(0, 48.w),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.w),
                ),
              ),
              child: const BaseText(
                text: '重新发送',
                fontSize: 17,
                color: Color(0xFF2074B4),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({
    required this.label,
    required this.value,
    this.valueColor = const Color(0xFF222222),
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: 32.w),
      alignment: Alignment.center,
      padding: EdgeInsets.only(right: 4.w),
      child: Row(
        children: [
          SizedBox(
            width: 76.w,
            child: BaseText(
              text: label,
              fontSize: 16,
              color: const Color(0xFF9A9FA5),
            ),
          ),
          Expanded(
            child: BaseText(
              text: value,
              fontSize: 16,
              maxLines: 2,
              textAlign: TextAlign.right,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyRecords extends StatelessWidget {
  const _EmptyRecords();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 70.h),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/ic_common_empty.png',
              width: 80.w,
              fit: BoxFit.fitWidth,
            ),
            SizedBox(height: 5.h),
            const BaseText(
              text: '暂无申请记录',
              fontSize: 15,
              color: Color(0xFF333333),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final Future<bool> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: const BaseText(
        text: '加载失败，点击重试',
        fontSize: 15,
        color: Color(0xFF999999),
      ).withOnTap(onTap: onRetry),
    );
  }
}
