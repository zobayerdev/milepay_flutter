// ignore_for_file: unused_import, constant_identifier_names

import 'dart:io';

import 'package:flutter/foundation.dart';

// Live Base URL
const String baseUrl = "https://milepay.zobayer.dev/api/v1";
// Local Base URL
// const String baseUrl = "http://localhost/personal-workspace/api/v1";

final class NetworkConstants {
  NetworkConstants._();
  static const ACCEPT = "Accept";
  static const APP_KEY = "App-Key";
  static const ACCEPT_LANGUAGE = "Accept-Language";
  static const ACCEPT_LANGUAGE_VALUE = "en";
  static const APP_KEY_VALUE = String.fromEnvironment("APP_KEY_VALUE");
  static const ACCEPT_TYPE = "application/json";
  static const AUTHORIZATION = "Authorization";
  static const CONTENT_TYPE = "content-Type";
}

final class Endpoints {
  Endpoints._();

  // * Auth
  static String logIn() => "/auth/login.php";

  // * Dashboard
  static String dashboard() => "/dashboard.php";

  // * Clients (GET optional ?id=, POST, PUT, DELETE ?id= or JSON body)
  static String clients({int? id}) =>
      id != null ? "/clients.php?id=$id" : "/clients.php";

  // * Projects (GET optional ?id=, POST, PUT, DELETE ?id= or JSON body)
  static String projects({int? id}) =>
      id != null ? "/projects.php?id=$id" : "/projects.php";

  // * Tasks (GET optional ?id= or ?project_id=, POST, PUT, DELETE ?id= or JSON body)
  static String tasks({int? id, int? projectId}) {
    if (id != null) return "/tasks.php?id=$id";
    if (projectId != null) return "/tasks.php?project_id=$projectId";
    return "/tasks.php";
  }

  // * Transactions (GET optional ?id=, POST, PUT, DELETE ?id= or JSON body)
  static String transactions({int? id}) =>
      id != null ? "/transactions.php?id=$id" : "/transactions.php";

  // * Meetings (GET optional ?id=, POST, PUT, DELETE ?id= or JSON body)
  static String meetings({int? id}) =>
      id != null ? "/meetings.php?id=$id" : "/meetings.php";
}
