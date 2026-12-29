import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/custom_textform_field.dart';
import 'package:milepay_flutter/common_widgets/no_data_widget.dart';
import 'package:milepay_flutter/common_widgets/waiting_widget.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/clients/model/client_model.dart';
import 'package:milepay_flutter/features/clients/widget/client_card.dart';
import 'package:milepay_flutter/features/clients/widget/client_form_sheet.dart';
import 'package:milepay_flutter/helpers/all_routes.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/navigation_service.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';
import 'package:milepay_flutter/networks/api_acess.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final cached = getClientsRxObj.dataFetcher.valueOrNull;
    if (cached is! Map || cached.isEmpty) {
      _loadClients(silent: true);
    }
  }

  Future<void> _loadClients({bool silent = false, bool force = false}) async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    final ok = await getClientsRxObj.fetchClients(silent: silent, force: force);
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (!ok) {
        final cached = getClientsRxObj.dataFetcher.valueOrNull;
        if (cached is! Map || cached.isEmpty) {
          _errorMessage = getClientsRxObj.message.isNotEmpty
              ? getClientsRxObj.message
              : tr('Could not load clients.', 'ক্লায়েন্ট লোড করা যায়নি।');
        }
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLang.notifier,
      builder: (context, _, _) {
        return Scaffold(
          backgroundColor: AppColors.cF9FAFB,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Clients', 'ক্লায়েন্টসমূহ'),
                        style: TextFontStyle.textStyle22c141A37Urbanist700,
                      ),
                      InkWell(
                        onTap: () => showClientFormSheet(context),
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 8.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.c10B981,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.add_rounded,
                                color: AppColors.cFFFFFF,
                                size: 18.sp,
                              ),
                              UIHelper.horizontalSpace(4.w),
                              Text(
                                tr('New', 'নতুন'),
                                style: TextFontStyle
                                    .textStyle14cFFFFFFUrbanist600,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 6.h,
                  ),
                  child: CustomTextFormField(
                    hintText: tr(
                      'Search clients by name, phone or company...',
                      'নাম, ফোন বা কোম্পানি দিয়ে খুঁজুন...',
                    ),
                    controller: _searchController,
                    borderColor: AppColors.cE5E7EB,
                    fillColor: AppColors.cFFFFFF,
                    textInputAction: TextInputAction.search,
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 20.sp,
                      color: AppColors.c6B7280,
                    ),
                    onChanged: (value) =>
                        setState(() => _query = value.trim().toLowerCase()),
                  ),
                ),
                UIHelper.verticalSpace(4.h),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.c10B981,
                    onRefresh: () => _loadClients(force: true),
                    child: StreamBuilder(
                      stream: getClientsRxObj.fillData,
                      builder: (context, snapshot) {
                        final raw = snapshot.data;
                        final hasValidMap = raw is Map && raw.isNotEmpty;

                        if (!hasValidMap && _isLoading) {
                          return const WaitingWidget();
                        }

                        if (!hasValidMap && _errorMessage != null) {
                          return ListView(
                            children: [
                              UIHelper.verticalSpace(80.h),
                              Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 24.w,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.error_outline_rounded,
                                        size: 46.sp,
                                        color: AppColors.c9CA3AF,
                                      ),
                                      UIHelper.verticalSpace(12.h),
                                      Text(
                                        _errorMessage!,
                                        textAlign: TextAlign.center,
                                        style: TextFontStyle
                                            .textStyle14c141A37Urbanist700,
                                      ),
                                      UIHelper.verticalSpace(14.h),
                                      ElevatedButton.icon(
                                        onPressed: () => _loadClients(),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.c10B981,
                                          foregroundColor: AppColors.cFFFFFF,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                          ),
                                        ),
                                        icon: Icon(
                                          Icons.refresh_rounded,
                                          size: 18.sp,
                                        ),
                                        label: Text(
                                          tr('Retry', 'আবার চেষ্টা করুন'),
                                          style: TextFontStyle
                                              .textStyle14cFFFFFFUrbanist600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        }

                        final all = raw is Map
                            ? ClientModel.listFromResponse(raw)
                            : <ClientModel>[];
                        final filtered = _query.isEmpty
                            ? all
                            : all.where((c) {
                                return c.name.toLowerCase().contains(_query) ||
                                    c.phone.toLowerCase().contains(_query) ||
                                    (c.company?.toLowerCase().contains(
                                          _query,
                                        ) ??
                                        false);
                              }).toList();

                        if (filtered.isEmpty) {
                          return ListView(
                            children: [
                              UIHelper.verticalSpace(90.h),
                              NoDataWidget(
                                title: tr(
                                  'No Clients Found',
                                  'কোনো ক্লায়েন্ট পাওয়া যায়নি',
                                ),
                                subtitle: tr(
                                  'Add a client to link projects and meetings.',
                                  'প্রজেক্ট ও মিটিং যুক্ত করতে ক্লায়েন্ট যোগ করুন।',
                                ),
                                icon: Icon(
                                  Icons.people_outline_rounded,
                                  size: 48.sp,
                                  color: AppColors.c9CA3AF,
                                ),
                              ),
                            ],
                          );
                        }

                        return ListView.separated(
                          padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 100.h),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              UIHelper.verticalSpace(12.h),
                          itemBuilder: (context, index) {
                            final client = filtered[index];
                            return ClientCard(
                              client: client,
                              onTap: () => NavigationService.navigateToWithArgs(
                                Routes.clientDetailsScreen,
                                {'id': client.id},
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
