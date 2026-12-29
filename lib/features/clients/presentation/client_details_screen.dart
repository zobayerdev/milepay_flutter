import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/custom_button.dart';
import 'package:milepay_flutter/common_widgets/filter_chip_row.dart';
import 'package:milepay_flutter/common_widgets/milepay_app_bar.dart';
import 'package:milepay_flutter/common_widgets/waiting_widget.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/clients/model/client_model.dart';
import 'package:milepay_flutter/features/clients/widget/client_form_sheet.dart';
import 'package:milepay_flutter/features/meetings/model/meeting_model.dart';
import 'package:milepay_flutter/features/meetings/widget/meeting_card.dart';
import 'package:milepay_flutter/features/meetings/widget/meeting_form_sheet.dart';
import 'package:milepay_flutter/features/projects/model/project_model.dart';
import 'package:milepay_flutter/features/projects/widget/project_card.dart';
import 'package:milepay_flutter/helpers/all_routes.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/loading_helper.dart';
import 'package:milepay_flutter/helpers/navigation_service.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';
import 'package:milepay_flutter/networks/api_acess.dart';

class ClientDetailsScreen extends StatefulWidget {
  final int clientId;

  const ClientDetailsScreen({super.key, required this.clientId});

  @override
  State<ClientDetailsScreen> createState() => _ClientDetailsScreenState();
}

class _ClientDetailsScreenState extends State<ClientDetailsScreen> {
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    await Future.wait([
      getClientDetailsRxObj.fetchClientDetails(id: widget.clientId),
      getProjectsRxObj.fetchProjects(),
      getMeetingsRxObj.fetchMeetings(),
    ]);
  }

  Future<void> _deleteClient(ClientModel client) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Delete Client',
      message: 'Permanently delete "${client.name}"?',
    );
    if (!confirmed) return;
    deleteClientRxObj
        .deleteClient(id: client.id)
        .waitingForFutureWithoutBg()
        .then((isSuccess) {
          if (isSuccess == true) {
            getClientsRxObj.fetchClients();
            NavigationService.goBackCall();
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cF9FAFB,
      body: SafeArea(
        child: StreamBuilder(
          stream: getClientDetailsRxObj.fillData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const WaitingWidget();
            }

            final raw = snapshot.data;
            final client = raw is Map
                ? ClientModel.singleFromResponse(raw)
                : null;

            if (client == null || client.id != widget.clientId) {
              return Column(
                children: [
                  const MilePayAppBar(title: 'Client Details'),
                  const Expanded(child: WaitingWidget()),
                ],
              );
            }

            final initial = client.name.isNotEmpty
                ? client.name[0].toUpperCase()
                : 'C';

            return Column(
              children: [
                MilePayAppBar(
                  title: client.name,
                  subtitle: client.company,
                  actions: [
                    IconButton(
                      onPressed: () =>
                          showClientFormSheet(context, client: client),
                      icon: Icon(
                        Icons.edit_outlined,
                        color: AppColors.c141A37,
                        size: 20.sp,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _deleteClient(client),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.cDC2626,
                        size: 20.sp,
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.c10B981,
                    onRefresh: _refresh,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 32.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(18.w),
                            decoration: BoxDecoration(
                              color: AppColors.cFFFFFF,
                              borderRadius: BorderRadius.circular(18.r),
                              border: Border.all(color: AppColors.cE5E7EB),
                            ),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 32.r,
                                  backgroundColor: AppColors.cDCFCE7,
                                  child: Text(
                                    initial,
                                    style: TextFontStyle
                                        .textStyle24c141A37Urbanist600
                                        .copyWith(color: AppColors.c10B981),
                                  ),
                                ),
                                UIHelper.verticalSpace(12.h),
                                Text(
                                  client.name,
                                  style: TextFontStyle
                                      .textStyle18c141A37Urbanist600,
                                ),
                                if (client.company != null) ...[
                                  UIHelper.verticalSpace(2.h),
                                  Text(
                                    client.company!,
                                    style: TextFontStyle
                                        .textStyle13c4B5563Urbanist500,
                                  ),
                                ],
                                UIHelper.verticalSpace(14.h),
                                const Divider(
                                  height: 1,
                                  color: AppColors.cE5E7EB,
                                ),
                                UIHelper.verticalSpace(12.h),
                                if (client.phone.isNotEmpty)
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.phone_outlined,
                                        size: 18.sp,
                                        color: AppColors.c6B7280,
                                      ),
                                      UIHelper.horizontalSpace(10.w),
                                      Text(
                                        client.phone,
                                        style: TextFontStyle
                                            .textStyle14c141A37Urbanist500,
                                      ),
                                    ],
                                  ),
                                if (client.email != null) ...[
                                  UIHelper.verticalSpace(8.h),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.email_outlined,
                                        size: 18.sp,
                                        color: AppColors.c6B7280,
                                      ),
                                      UIHelper.horizontalSpace(10.w),
                                      Expanded(
                                        child: Text(
                                          client.email!,
                                          style: TextFontStyle
                                              .textStyle14c141A37Urbanist500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (client.address != null) ...[
                                  UIHelper.verticalSpace(8.h),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on_outlined,
                                        size: 18.sp,
                                        color: AppColors.c6B7280,
                                      ),
                                      UIHelper.horizontalSpace(10.w),
                                      Expanded(
                                        child: Text(
                                          client.address!,
                                          style: TextFontStyle
                                              .textStyle14c141A37Urbanist500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                UIHelper.verticalSpace(16.h),
                                CustomButton(
                                  name: 'Chat on WhatsApp',
                                  isPlainButton: true,
                                  color: AppColors.c25D366,
                                  borderColor: AppColors.c25D366,
                                  borderRadius: 12.r,
                                  height: 46.h,
                                  iconPrefix: Icon(
                                    Icons.chat_rounded,
                                    color: AppColors.cFFFFFF,
                                    size: 19.sp,
                                  ),
                                  textStyle: TextFontStyle
                                      .textStyle14cFFFFFFUrbanist600,
                                  onCallBack: () => openWhatsApp(
                                    whatsappUrl: client.whatsappUrl,
                                    phone: client.phone,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          UIHelper.verticalSpace(22.h),
                          SectionHeader(
                            title: 'Projects',
                            actionLabel: '+ Add',
                            onAction: () =>
                                NavigationService.navigateToWithArgs(
                                  Routes.projectFormScreen,
                                  {'clientId': client.id},
                                ),
                          ),
                          UIHelper.verticalSpace(10.h),
                          StreamBuilder(
                            stream: getProjectsRxObj.fillData,
                            builder: (context, projSnap) {
                              final pRaw = projSnap.data;
                              final clientProjects = pRaw is Map
                                  ? ProjectModel.listFromResponse(pRaw)
                                        .where((p) => p.clientId == client.id)
                                        .toList()
                                  : <ProjectModel>[];

                              if (clientProjects.isEmpty) {
                                return Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.cFFFFFF,
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: AppColors.cE5E7EB,
                                    ),
                                  ),
                                  child: Text(
                                    'No projects linked to this client.',
                                    textAlign: TextAlign.center,
                                    style: TextFontStyle
                                        .textStyle13c4B5563Urbanist500,
                                  ),
                                );
                              }

                              return ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: clientProjects.length,
                                separatorBuilder: (_, _) =>
                                    UIHelper.verticalSpace(10.h),
                                itemBuilder: (context, index) => ProjectCard(
                                  project: clientProjects[index],
                                  onTap: () =>
                                      NavigationService.navigateToWithArgs(
                                        Routes.projectDetailsScreen,
                                        {'id': clientProjects[index].id},
                                      ),
                                ),
                              );
                            },
                          ),
                          UIHelper.verticalSpace(22.h),
                          SectionHeader(
                            title: 'Meetings',
                            actionLabel: '+ Add',
                            onAction: () => showMeetingFormSheet(
                              context,
                              preselectedClientId: client.id,
                            ),
                          ),
                          UIHelper.verticalSpace(10.h),
                          StreamBuilder(
                            stream: getMeetingsRxObj.fillData,
                            builder: (context, meetSnap) {
                              final mRaw = meetSnap.data;
                              final clientMeetings = mRaw is Map
                                  ? MeetingModel.listFromResponse(mRaw)
                                        .where((m) => m.clientId == client.id)
                                        .toList()
                                  : <MeetingModel>[];

                              if (clientMeetings.isEmpty) {
                                return Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.cFFFFFF,
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: AppColors.cE5E7EB,
                                    ),
                                  ),
                                  child: Text(
                                    'No meetings linked to this client.',
                                    textAlign: TextAlign.center,
                                    style: TextFontStyle
                                        .textStyle13c4B5563Urbanist500,
                                  ),
                                );
                              }

                              return ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: clientMeetings.length,
                                separatorBuilder: (_, _) =>
                                    UIHelper.verticalSpace(10.h),
                                itemBuilder: (context, index) => MeetingCard(
                                  meeting: clientMeetings[index],
                                  onEdit: () => showMeetingFormSheet(
                                    context,
                                    meeting: clientMeetings[index],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
