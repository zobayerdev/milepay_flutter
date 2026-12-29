import 'package:milepay_flutter/features/auth/data/rx_post_login/rx.dart';
import 'package:milepay_flutter/features/clients/data/rx_delete_client/rx.dart';
import 'package:milepay_flutter/features/clients/data/rx_get_client_details/rx.dart';
import 'package:milepay_flutter/features/clients/data/rx_get_clients/rx.dart';
import 'package:milepay_flutter/features/clients/data/rx_post_client/rx.dart';
import 'package:milepay_flutter/features/clients/data/rx_put_client/rx.dart';
import 'package:milepay_flutter/features/dashboard/data/rx_get_dashboard/rx.dart';
import 'package:milepay_flutter/features/meetings/data/rx_delete_meeting/rx.dart';
import 'package:milepay_flutter/features/meetings/data/rx_get_meetings/rx.dart';
import 'package:milepay_flutter/features/meetings/data/rx_post_meeting/rx.dart';
import 'package:milepay_flutter/features/meetings/data/rx_put_meeting/rx.dart';
import 'package:milepay_flutter/features/projects/data/rx_delete_project/rx.dart';
import 'package:milepay_flutter/features/projects/data/rx_delete_task/rx.dart';
import 'package:milepay_flutter/features/projects/data/rx_get_project_details/rx.dart';
import 'package:milepay_flutter/features/projects/data/rx_get_projects/rx.dart';
import 'package:milepay_flutter/features/projects/data/rx_get_tasks/rx.dart';
import 'package:milepay_flutter/features/projects/data/rx_post_project/rx.dart';
import 'package:milepay_flutter/features/projects/data/rx_post_task/rx.dart';
import 'package:milepay_flutter/features/projects/data/rx_put_project/rx.dart';
import 'package:milepay_flutter/features/projects/data/rx_put_task/rx.dart';
import 'package:milepay_flutter/features/transactions/data/rx_delete_transaction/rx.dart';
import 'package:milepay_flutter/features/transactions/data/rx_get_transactions/rx.dart';
import 'package:milepay_flutter/features/transactions/data/rx_post_transaction/rx.dart';
import 'package:milepay_flutter/features/transactions/data/rx_put_transaction/rx.dart';
import 'package:rxdart/subjects.dart';

// Auth
PostLoginRx postLoginRxObj = PostLoginRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

// Dashboard
GetDashboardRx getDashboardRxObj = GetDashboardRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

// Clients
GetClientsRx getClientsRxObj = GetClientsRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

GetClientDetailsRx getClientDetailsRxObj = GetClientDetailsRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

PostClientRx postClientRxObj = PostClientRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

PutClientRx putClientRxObj = PutClientRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

DeleteClientRx deleteClientRxObj = DeleteClientRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

// Projects
GetProjectsRx getProjectsRxObj = GetProjectsRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

GetProjectDetailsRx getProjectDetailsRxObj = GetProjectDetailsRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

PostProjectRx postProjectRxObj = PostProjectRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

PutProjectRx putProjectRxObj = PutProjectRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

DeleteProjectRx deleteProjectRxObj = DeleteProjectRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

// Tasks
GetTasksRx getTasksRxObj = GetTasksRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

PostTaskRx postTaskRxObj = PostTaskRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

PutTaskRx putTaskRxObj = PutTaskRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

DeleteTaskRx deleteTaskRxObj = DeleteTaskRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

// Transactions
GetTransactionsRx getTransactionsRxObj = GetTransactionsRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

PostTransactionRx postTransactionRxObj = PostTransactionRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

PutTransactionRx putTransactionRxObj = PutTransactionRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

DeleteTransactionRx deleteTransactionRxObj = DeleteTransactionRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

// Meetings
GetMeetingsRx getMeetingsRxObj = GetMeetingsRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

PostMeetingRx postMeetingRxObj = PostMeetingRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

PutMeetingRx putMeetingRxObj = PutMeetingRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);

DeleteMeetingRx deleteMeetingRxObj = DeleteMeetingRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map>(),
);
