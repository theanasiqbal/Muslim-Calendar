import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:muslim_calendar/common/widgets/customSnackbar.dart';
import 'package:muslim_calendar/utils/helpers/user_preference.dart';
import 'package:muslim_calendar/utils/local_storage/storage_utility.dart';
import 'package:muslim_calendar/utils/helpers/helper_functions.dart'; // 👈 where your _handleUnauthorizedAccess() lives

class THttpHelper {
  // 🧩 Helper to detect 401 or "unauthorized" and trigger signout
  static Future<void> _checkUnauthorized(http.Response response) async {
    try {
      final Map<String, dynamic>? data =
          response.body.isNotEmpty ? jsonDecode(response.body) : null;

      final message = data?['message']?.toString().toLowerCase() ?? '';

      if (response.statusCode == 401 || message.contains('unauthorized')) {
        CustomSnackBar.showError(message: "Let's set things up once more");
        await THelperFunctions.handleUnauthorizedAccess();
      }
    } catch (e) {
      print("⚠️ Unauthorized check error: $e");
    }
  }

  // Generic GET request
  static Future<T> get<T>({
    required String endpoint,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, String>? headers,
  }) async {
    final response = await http.get(Uri.parse(endpoint));

    await _checkUnauthorized(response);

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      return fromJson(data);
    } else {
      throw Exception('GET failed with status: ${response.statusCode}');
    }
  }

  // Generic POST request
  static Future<T> post<T>({
    required String endpoint,
    required Map<String, dynamic> requestData,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, String>? headers,
  }) async {
    final accessToken = UserPreferencesUtils.getAccessToken;
    print(endpoint);
    print("Inside Post Method Request Data $requestData");

    final response = await http.post(
      Uri.parse(endpoint),
      body: jsonEncode(requestData),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );

    // await _checkUnauthorized(response);

    final Map<String, dynamic> responseData = jsonDecode(response.body);
    print(response.statusCode);
    print("Inside Post Method response Body ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      return fromJson(responseData);
    } else if (response.statusCode == 500 || response.statusCode == 501) {
      throw "An error occurred. Please try again.";
    } else {
      final String errorMessage =
          responseData['message'] ?? 'An error occurred. Please try again.';
      throw (errorMessage);
    }
  }

  // Generic PUT request
  static Future<T> put<T>({
    required String endpoint,
    required Map<String, dynamic> requestData,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, String>? headers,
  }) async {
    try {
      final accessToken = UserPreferencesUtils.getAccessToken;
      final response = await http.put(
        Uri.parse(endpoint),
        body: jsonEncode(requestData),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
          'Authorization': 'Bearer $accessToken',
          ...?headers,
        },
      );

      await _checkUnauthorized(response);

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return fromJson(responseData);
      } else {
        final String errorMessage = responseData['message'] ??
            'PUT failed with status: ${response.statusCode}';
        throw (errorMessage);
      }
    } catch (e) {
      rethrow;
    }
  }

  // Generic DELETE request
  static Future<T> delete<T>({
    required String endpoint,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic>? requestData,
    Map<String, String>? headers,
  }) async {
    try {
      final accessToken = UserPreferencesUtils.getAccessToken;
      final response = await http.delete(
        Uri.parse(endpoint),
        body: requestData != null ? jsonEncode(requestData) : null,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
          'Authorization': 'Bearer $accessToken',
          ...?headers,
        },
      );

      await _checkUnauthorized(response);

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return fromJson(responseData);
      } else {
        final String errorMessage = responseData['message'] ??
            'DELETE failed with status: ${response.statusCode}';
        throw (errorMessage);
      }
    } catch (e) {
      rethrow;
    }
  }
}
