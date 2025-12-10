import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import '../models/home_response.dart';
import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart';
import '../models/show_participant.dart';
import 'package:mime/mime.dart';
import '../models/leaderboard.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:io';
import 'dart:async';
import '../models/payment.dart';

/// Thrown when the backend is down / unreachable or explicitly in maintenance.
class ServerMaintenanceException implements Exception {
  final String message;
  ServerMaintenanceException([this.message = 'Server under maintenance']);
  @override
  String toString() => 'ServerMaintenanceException: $message';
}

class ApiService {
   static const String baseUrl = 'http://192.168.1.72:7000/';  // Local server
   // static const String baseUrl = 'http://5.189.159.18:7000/'; 
   // static const String baseUrl = 'http://www.cipher-tech.com/'; // Production server
   //static const String baseUrl = 'http://www.cryptextechnologies.com/';
  // Created by :- Cryptex-Harshal
  // purpose :- This is Api which is use for login the user using the email and password
  static Future<dynamic> loginUser(String email, String password) async {
    final uri = Uri.parse(
      '${baseUrl}api/v1/users/login_user',
    ).replace(queryParameters: {'email': email, 'password': password});

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    final prefs = await SharedPreferences.getInstance();
    try {
      final data = jsonDecode(response.body);
      if (data['status'] == 200) {
        final token = data['token'];
        final userId = data['user_id'];
        // If the token exists, save it in SharedPreferences
        if (token != null) {
          await prefs.setString('auth_token', token);
          await prefs.setString('user_email', email);
          await prefs.setInt('user_id', userId);
          await prefs.setInt(
            'token_timestamp',
            DateTime.now().millisecondsSinceEpoch,
          );

          final imageUrl = data['image_url'];
          if (imageUrl != null) {
            await prefs.setString('user_image_url', imageUrl);
          } else {
            await prefs.remove('user_image_url');
          }
          print("Saved auth token: $token");
          // Now that we have the userId, call registerDeviceToken to register the FCM token
          if (userId > 0) {
            await registerDeviceToken(userId: userId);
          }
          return data;
        }
      } else {
        print("Login failed: ${data['message']}");
        return {'status': data['status'], 'message': data['message']};
      }
    } catch (e) {
      print("Error decoding response: $e");
      return {
        'status': response.statusCode,
        'message': 'Invalid email or password',
      };
    }
  }

  // Created by :- Harshal@cryptextechnologies.com
  // purpose :- This is the signup user api for uses of new signup user this is taking the
  //unwanted paremeter this is the endpints to taking the multiple paremeter using email password conuntry
  static Future<dynamic> signUpUser({
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phoneNo,
    required String countryCode,
    required String state,
    required String city,
    required String country,
  }) async {
    final url = Uri.parse('${baseUrl}api/v1/users/signup_user');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          "user": {
            "email": email,
            "password": password,
            "password_confirmation": passwordConfirmation,
            "address_attributes": {
              "state": state,
              "city": city,
              "country": country,
            },
          },
          "contact": {"phone_no": phoneNo, "country_code": countryCode},
        }),
      );

      final data = jsonDecode(response.body);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', email);
      await prefs.setString("user_phone", phoneNo);
      await prefs.setString("user_city", city);
      await prefs.setString("user_state", state);
      await prefs.setString("user_country", country);

      if (response.statusCode == 200) {
        final imageUrl = data['image_url'];
        if (imageUrl != null) {
          await prefs.setString('user_image_url', imageUrl);
        }
        print("Signup successful: ${data['message']}");
        return {"success": true, "message": data['message'], "data": data};
      } else {
        final errorMessage = data['message'];
        String formattedMessage;

        if (errorMessage is List) {
          formattedMessage = errorMessage.join('\n');
        } else if (errorMessage is String) {
          formattedMessage = errorMessage;
        } else {
          formattedMessage = "Unknown error occurred.";
        }

        print("Signup failed (${response.statusCode}): $formattedMessage");
        return {"success": false, "message": formattedMessage, "data": data};
      }
    } catch (e) {
      print("Signup exception: $e");
      return {"success": false, "message": "Something went wrong. Please try again."};
    }
  }

  // ------------------Send OTP ------------------
  // Created by :- Harshal.lonare@cryptextechonlogies.com
  // purpose :- This is the sendotp api mainly it is the use for
  // sending 4 digit pin using third party gem.
  static Future<Map<String, dynamic>> sendOtp({required String phoneNo}) async {
    final url = Uri.parse('${baseUrl}api/v1/users/send_otp');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'phone_no': phoneNo.trim()}),
    );
    final data = jsonDecode(response.body);

    return data;
  }

  // --------------- verify otp -----------------------
  // created by :- harshal@cryptextechnologiee.com
  // purpose :- This is verify otp api for uses the verfication of
  // send otp using the twillio acccount
  static Future<Map<String, dynamic>> verifyOtp({
    required String phoneNo,
    required String enteredOtpPin,
  }) async {
    final url = Uri.parse('${baseUrl}api/v1/users/verify_otp');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'phone_no': phoneNo, // ensure no whitespace
        'otp_code': enteredOtpPin.trim(),
      }),
    );
    return jsonDecode(response.body);
  }

  // -------- forgot password -----------
  // Created by :- Harshal@cryptextechonlogies.com
  // purpose :- This is forgot password endppints for changing the password
  // using the devise mailer the password it is generated by the user
  static Future<String?> forgotPassword(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';

    final url = Uri.parse(
      '${baseUrl}api/v1/users/forgot_password?email=$email',
    );
    final response = await http.get(
      url,
      headers: {'Authorization': token, 'Content-Type': 'application/json'},
    );
    final Map<String, dynamic> data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['reset_password_token'] != null) {
      return data['reset_password_token'];
    } else {
      throw Exception(data['message'] ?? 'Password reset failed');
    }
  }

  // ----- logout user --------------
  // Created by :- Harshal.lonare@cryptextechonlogies.com
  // purpose :- This the logout user endpoints for the Session logout
  // of the login user mainly its is succesefully working
  static Future<bool> logoutUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      print("No auth token found.");
      return false;
    }
    final url = Uri.parse('${baseUrl}api/v1/users/logout_user');
    final response = await http.delete(
      url,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      await prefs.remove('auth_token');
      print("Passed - Logout success.");
      return true;
    } else {
      print("Failed - Logout failed: ${response.body}");
      return false;
    }
  }

  // --------------------- Edit user profile -------------------
  // created by :- harshal@cryptex
  // purspose by :- this is api created for the edit user profile for the update the user profile
  static Future<Map<String, dynamic>> updateUserProfile({
    required String authToken,
    Map<String, dynamic>? user,
    Map<String, dynamic>? address,
  }) async {
    final url = Uri.parse('${baseUrl}api/v1/users/edit_user_profile');

    final Map<String, dynamic> body = {};
    if (user != null) body['user'] = user;
    if (address != null) body['address'] = address;

    final response = await http.patch(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to update profile: ${response.body}');
    }
  }

  // ------------------ Upload Profile Image ------------------
  // Created by :- Harshal.lonare@cryptextechonlogies.com3
  // purspose :- this is the upload image for the upload the user
  // profile for capture picture and store the image in the backend
  static Future<String?> uploadProfileImage(XFile imageFile) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null) {
      print("No auth token found");
      return null;
    }
    final url = Uri.parse('${baseUrl}api/v1/users/upload_image');
    var request = http.MultipartRequest('POST', url)
      ..headers['Authorization'] = 'Bearer $token'
      ..headers['Accept'] = 'application/json';
    if (kIsWeb) {
      final bytes = await imageFile.readAsBytes();
      final mimeType = lookupMimeType(imageFile.name) ?? 'image/jpeg';
      final typeParts = mimeType.split('/');
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: imageFile.name,
          contentType: MediaType(typeParts[0], typeParts[1]),
        ),
      );
    } else {
      final mimeType = lookupMimeType(imageFile.path) ?? 'image/jpeg';
      final typeParts = mimeType.split('/');
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          contentType: MediaType(typeParts[0], typeParts[1]),
        ),
      );
    }
    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      if (data['status'] == 200 && data['user']?['image_url'] != null) {
        final newImageUrl = data['user']['image_url'] as String;
        await prefs.setString('user_image_url', newImageUrl);
        return newImageUrl;
      } else {
        print("Upload failed: ${data['message']}");
        return null;
      }
    } catch (e) {
      print("Error uploading image: $e");
      return null;
    }
  }

  // ------------------ User Profile ------------------
  // created by :- harshal.cryptextechnologies.com
  // purpose :- This is the api created to upload the user
  // profile in the profile using the selfe option

  static Future<Map<String, dynamic>> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null) {
      return {'status': 400, 'message': 'Auth token missing'};
    }
    final url = Uri.parse('${baseUrl}api/v1/users/user_profile');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data;
      } else {
        return {
          'status': response.statusCode,
          'message': 'Failed to fetch profile',
          'body': response.body,
        };
      }
    } catch (e) {
      return {
        'status': 500,
        'message': 'Error fetching profile',
        'error': e.toString(),
      };
    }
  }

  // ------------------ Devices Token -----------
  // Created by :- Harshal.lonare@cryptextechonlogies.com
  // purpose :-  This Api use to generate the devives token to ensure to
  // firebasse to send the message in the perticular verfied devices
  static Future<void> registerDeviceToken({required int userId}) async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();

      if (fcmToken == null) {
        print("FCM Token is null");
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        print("Auth token not found");
        return;
      }

      final uri = Uri.parse('${baseUrl}api/v1/device_tokens');

      // Send the POST request
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'token': fcmToken,
          'platform': 'android',
          'user_id': userId.toString(),
        }),
      );

      // Check the response status
      if (response.statusCode == 200) {
        print('Device token registered successfully');
      } else {
        print('Failed to register device token: ${response.body}');
      }
    } catch (e) {
      print('Error registering device token: $e');
    }
  }

  // ------------------ HOME --------------------
  // Created by :- Harshal.lonare@cryptextechonlogies.com
  // purpose :- This is Api is created by the home page to fetch the all data like user
  // datails. user contest the participants and the other deatails in the home page
  static Future<HomeResponse> getHomeIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final url = Uri.parse('${baseUrl}api/v1/homes');
    try {
      final response = await http
          .get(
            url,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        print("Home API data: $jsonData");
        return HomeResponse.fromJson(jsonData);
      }

      if (response.statusCode == 503 || response.statusCode == 500) {
        String msg = 'Service unavailable (${response.statusCode})';
        try {
          final parsed = jsonDecode(response.body);
          if (parsed is Map && parsed['message'] != null)
            msg = parsed['message'];
        } catch (_) {}
        throw ServerMaintenanceException(msg);
      }

      throw Exception('There is Not Data Paresent: ${response.statusCode}');
    } on SocketException catch (e) {
      // connection refused / no route to host
      throw ServerMaintenanceException(e.message);
    } on TimeoutException catch (_) {
      throw ServerMaintenanceException('Request timed out');
    } catch (e) {
      rethrow;
    }
  }

  /// Lightweight health check - hits a small /health (or other) endpoint.
  /// Returns true when server responds 200. Throws SocketException / TimeoutException
  /// or ServerMaintenanceException on 5xx to let UI decide navigation.
  static Future<bool> pingServer({
    int timeoutSeconds = 3,
    String path = 'health',
   }) async {
    final url = Uri.parse('$baseUrl$path');
    try {
      final response = await http
          .get(url)
          .timeout(Duration(seconds: timeoutSeconds));
      if (response.statusCode == 200) return true;
      if (response.statusCode == 503 || response.statusCode == 500) {
        String msg = 'Service unavailable (${response.statusCode})';
        try {
          final parsed = jsonDecode(response.body);
          if (parsed is Map && parsed['message'] != null)
            msg = parsed['message'];
        } catch (_) {}
        throw ServerMaintenanceException(msg);
      }
      // Non-200 non-5xx responses considered "not healthy" but not maintenance
      return false;
    } on SocketException {
      rethrow;
    } on TimeoutException {
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  /// Lightweight TCP-level ping: attempts to open a TCP socket to the server host:port.
  /// Useful when no /health endpoint exists (detects ECONNREFUSED quickly).
  static Future<bool> pingTcp({
    Duration timeout = const Duration(seconds: 2),
  }) async {
    final uri = Uri.parse(baseUrl);
    final host = uri.host;
    final port = uri.hasPort && uri.port != 0
        ? uri.port
        : (uri.scheme == 'https' ? 443 : 80);
    try {
      final socket = await Socket.connect(host, port, timeout: timeout);
      socket.destroy();
      return true;
    } on SocketException {
      rethrow;
    } on TimeoutException {
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  // ------------------ like Participant --------------------
  static Future<http.Response> likeParticipant(
    int participantId,
    String token, {
    bool toggle = true,
  }) async {
    final url = Uri.parse('${baseUrl}api/v1/homes/like_participant');
    final body = jsonEncode({
      'participant_id': participantId,
      'action': toggle ? 'like' : 'unlike',
    });
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: body,
    );
    return response;
  }

  // ------------------- get like from participant --------------------
  static Future<http.Response> getLikeFromParticipant(String token) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final url = Uri.parse('${baseUrl}api/v1/homes/get_liked_participant');
     final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return response;
  }

  // purpose :- This is api created for the fetch the user sharable
  //image link when user can show the participant images
  // static Future<ShowParticipant> getShowParticipant(
  //   int userId,
  //   int participantId,
  // ) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final token = prefs.getString('auth_token');
  //   final url = Uri.parse(
  //     '${baseUrl}api/v1/users/show_participant?user_id=$userId&id=$participantId',
  //   );
  //   final response = await http.get(
  //     url,
  //     headers: {
  //       'Content-Type': 'application/json',
  //       'Accept': 'application/json',
  //       if (token != null) 'Authorization': 'Bearer $token',
  //     },
  //   );
  //   if (response.statusCode == 200) {
  //     final jsonData = jsonDecode(response.body);
  //     return ShowParticipant.fromJson(jsonData);
  //   } else {
  //     throw Exception('Failed to load participant: ${response.statusCode}');
  //   }
  // }

  // created by :- the Purppose of this api is to create the participant in the
  // contest and the user can be upload the image in the contest
  // purpose :-  this is endpoint use to crete a participant in the contests
  // using this endpoints the participant is susscesfully
  // static Future<Map<String, dynamic>> createParticipant({
  //   required String contestName,
  //   required String title,
  //   required String description,
  //   required XFile imageFile,
  //   required String authToken,
  // }) async {
  //   final url = Uri.parse("${baseUrl}api/v1/homes/create_participant");
  //   var request = http.MultipartRequest('POST', url)
  //     ..headers.addAll({
  //       'Authorization': 'Bearer $authToken',
  //       'Accept': 'application/json',
  //     })
  //     ..fields['contest_name'] = contestName
  //     ..fields['participant[title]'] = title
  //     ..fields['participant[description]'] = description;
  //   if (kIsWeb) {
  //     final bytes = await imageFile.readAsBytes();
  //     request.files.add(
  //       http.MultipartFile.fromBytes('image', bytes, filename: imageFile.name),
  //     );
  //   } else {
  //     request.files.add(
  //       await http.MultipartFile.fromPath('image', imageFile.path),
  //     );
  //   }
  //   final response = await request.send();
  //   final respStr = await response.stream.bytesToString();

  //   try {
  //     final decoded = jsonDecode(respStr);
  //     return decoded is Map<String, dynamic>
  //         ? decoded
  //         : {'status': 'error', 'message': 'Unexpected response format'};
  //   } catch (e) {
  //     return {'status': 'error', 'message': 'Invalid server response'};
  //   }
  // }

  static Future<Map<String, dynamic>> createParticipant({
    required String contestName,
    required String title,
    required String description,
    required XFile imageFile,
    required String authToken,
   }) async {
    final url = Uri.parse("${baseUrl}api/v1/homes/create_participant");

    var request = http.MultipartRequest('POST', url)
      ..headers.addAll({
        'Authorization': 'Bearer $authToken',
        'Accept': 'application/json',
      })
      ..fields['contest_name'] = contestName
      ..fields['participant[title]'] = title
      ..fields['participant[description]'] = description;

    if (kIsWeb) {
      final bytes = await imageFile.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes('image', bytes, filename: imageFile.name),
      );
    } else {
      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );
    }

    final streamedResponse = await request.send();
    final responseBody = await streamedResponse.stream.bytesToString();
    final statusCode = streamedResponse.statusCode;

    // Try decoding JSON
    Map<String, dynamic> decoded = {};
    try {
      decoded = jsonDecode(responseBody);
    } catch (_) {
      return {
        "success": false,
        "statusCode": statusCode,
        "message": "Invalid server response"
      };
    }

    // Return success/failure clearly
    return {
      "success": statusCode >= 200 && statusCode < 300,
      "statusCode": statusCode,
      "data": decoded,
    };
  }

  // created by :- harshal.cryptextechnologies.com
  // purpose :- This is the to update the participant ( discription ,
  // caption) in the contest and change the paramater using the api
  // static Future<Map<String, dynamic>> updateParticipant({
  //   required int participantId,
  //   required String title,
  //   required String description,
  //   String? imagePath,
  // }) async {
  //   final token = await _getAuthToken();
  //   final url = Uri.parse(
  //     "${baseUrl}api/v1/update_participant?auth_token=$token",
  //   );

  //   var request = http.MultipartRequest('PATCH', url)
  //     ..fields['id'] = participantId.toString()
  //     ..fields['title'] = title
  //     ..fields['description'] = description
  //     ..headers['Authorization'] = 'Bearer $token';
  //   if (imagePath != null && imagePath.isNotEmpty) {
  //     request.files.add(await http.MultipartFile.fromPath('image', imagePath));
  //   }

  //   final response = await request.send();
  //   final respStr = await response.stream.bytesToString();
  //   return jsonDecode(respStr);
  // }

  // ------------------------ LeaderBoard  ----------------------
  // created by :- harshal.cryptextechnologies.com
  // purpose :- This is api created by for the fetch data of laderboard
  // in the contest using month & Yaer as a query paremeter

  static Future<List<Leaderboard>> fetchLeaderboard() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final url = Uri.parse('${baseUrl}api/v1/homes/leaderboard');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        if (jsonResponse['status'] == 200 && jsonResponse['contests'] != null) {
          final contestsJson = jsonResponse['contests'] as List<dynamic>;

          return contestsJson
              .map((json) => Leaderboard.fromJson(json as Map<String, dynamic>))
              .toList();
        } else {
          print("API returned error: ${jsonResponse['message']}");
          return [];
        }
      } else {
        print("Failed to load leaderboard: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Exception fetching leaderboard: $e");
      return [];
    }
  }

  // ----------------- Ongoing Contest -------------------
  // created by :- harshal.cryptextechnologies,com
  // purpose :- This is api created for the fetch the ongoing contests for the home page and give the pop-up page in the
  // home page with the ongoing contests
  static Future<List<Map<String, dynamic>>> fetchOngoingContests() async {
    final url = Uri.parse('${baseUrl}api/v1/homes/ongoing_comp');
    final token = await _getAuthToken();

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        final rawList =
            jsonResponse['data'] ?? jsonResponse['ongoing_competitions'] ?? [];

        if (rawList is List) {
          return rawList
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
        } else {
          print(
            'fetchOngoingContests: unexpected data type: ${rawList.runtimeType}',
          );
          return [];
        }
      } else {
        print(
          'fetchOngoingContests failed: ${response.statusCode} ${response.body}',
        );
        return [];
      }
    } catch (e) {
      print('Exception in fetchOngoingContests: $e');
      return [];
    }
  }

  //----------------------------- winner History -------------------
  // created by :- harshal.lonare@cryprextechnologies.com
  // purpose :- Thsi is api created for the fetch the winners
  // history in the contest using the months and yaar.
  static Future<http.Response> fetchWinnerHistory({
    required int month,
    required int year,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null) {
      throw Exception('No auth token found. Please log in again.');
    }
    final url = Uri.parse('${baseUrl}api/v1/homes/winner_history').replace(
      queryParameters: {'month': month.toString(), 'year': year.toString()},
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        print('Winner History fetched successfully');
      } else if (response.statusCode == 404) {
        print('No contest winners declared for this month');
      } else {
        print('Error fetching winner history: ${response.statusCode}');
        print('Response body: ${response.body}');
      }

      return response;
    } catch (e) {
      print('Exception fetching winner history: $e');
      rethrow;
    }
  }

  // ------------------ CONTEST CATEGORIES ------------------
  // Created by :- Harshal@cryptextechonlogies.com
  // purpose :-  Categories this is endpoints to fetch the data from the
  // backend  like contest_categories, compettions and the upconings competitions
  // Ongoing competitions , and search from the competition list

  static Future<dynamic> getCategories() async {
    final token = await _getAuthToken();
    final url = Uri.parse(
      '${baseUrl}api/v1/contests_categories/categories?auth_token=$token',
    );
    return _getRequest(url);
  }

  static Future<dynamic> getCompetitions() async {
    final token = await _getAuthToken();
    final url = Uri.parse(
      '${baseUrl}api/v1/contests_categories/competitions?auth_token=$token',
    );
    return _getRequest(url);
  }

  static Future<dynamic> getCompetitionList() async {
    final token = await _getAuthToken();
    final url = Uri.parse(
      '${baseUrl}api/v1/contests_categories/competition_list?auth_token=$token',
    );
    return _getRequest(url);
  }

  static Future<dynamic> getCategoryList() async {
    final token = await _getAuthToken();
    final url = Uri.parse(
      '${baseUrl}api/v1/contests_categories/category_list?auth_token=$token',
    );
    return _getRequest(url);
  }

  //---------------- contact us ------------
  // created by :- harshal.lonare@cryptextechnologies.com
  // purpose :- Contact us  this endpoints use for the Post from the user
  // side , if it's any quries from user so user can be post the our Queries

  static Future<bool> sendContactUsMessage(
    String name,
    String email,
    String message,
  ) async {
    final url = Uri.parse('${baseUrl}api/v1/homes/new_contact');
    try {
      final response = await http.post(
        url,
        body: {'name': name, 'email': email, 'message': message},
      );
      if (response.statusCode == 200) {
        return true;
      } else {
        print("Contact Us failed: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Contact Us error: $e");
      return false;
    }
  }

  // ======================== Payments Integration(Razorpay) ========================
  //------------------Razorpay Payments for the ------------------
  // Created by :- harshal.cryptextechnologies.com
  // purpose :-
  static Future<Map<String, dynamic>> createOrder({
    required double amount,
    String currency = "INR",
  }) async {
    final token = await _getAuthToken();
    final url = Uri.parse('${baseUrl}api/v1/payments/create_order');

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'amount': amount, 'currency': currency}),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body); // { order_id, amount, currency }
    } else {
      throw Exception('Failed to create order: ${response.body}');
    }
  }

  //------------------------ Payment History ------------------
  // created by :- This is the api for show the payment history in the Accounts page
  static Future<http.Response> fetchPaymentHistoryRaw() async {
    final token = await _getAuthToken();
    final url = Uri.parse('${baseUrl}api/v1/payments/payment_history');
 
    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      return response;
    } catch (e) {
      final body = jsonEncode({
        'status': 500,
        'message': 'Exception fetching payment history',
        'error': e.toString(),
      });
      debugPrint('Exception fetching payment history: $e');
      return http.Response(body, 500, headers: {'content-type': 'application/json'});
    }
  }
 
  static Future<List<Payment>> fetchPaymentHistory() async {
    try {
      final response = await fetchPaymentHistoryRaw();
      final data = jsonDecode(response.body);
 
      if (response.statusCode == 200 && data['payments'] != null) {
        final List<dynamic> paymentsList = data['payments'];
        return paymentsList.map((p) => Payment.fromJson(p)).toList();
      } else {
        debugPrint('No payment history: ${data['message']}');
        return [];
      }
    } catch (e) {
      debugPrint('Error parsing payment history: $e');
      return [];
    }
  }

  //------------------ payment details --------------------
  // created by :- harshal.cryptextechnologies.com
  // purpose :- This is api created fo
  static Future<Map<String, dynamic>> paymentDetails({
    required String accountType,
    String? address,
    String? ifsc,
    String? accountNumber,
    String? acccountName,
  }) async {
    final token = await _getAuthToken();
    if (token.isEmpty) {
      return {'status': 401, 'message': 'Authentication token missing'};
    }
    if (accountType.trim().isEmpty) {
      return {
        'status': 422,
        'message': 'Invalid payment details: account_type required',
      };
    }
    final Map<String, dynamic> body = {'account_type': accountType};

    if (accountType == 'vpa') {
      if (address == null ||
          address.trim().isEmpty ||
          acccountName == null ||
          acccountName.trim().isEmpty) {
        return {
          'status': 502,
          'message': 'Invalid VPA.Please enter a valid VPA address',
        };
      }
      body.addAll({'account_vpa': address, 'account_name': acccountName});
    } else if (accountType == 'bank_account') {
      if (ifsc == null ||
          ifsc.trim().isEmpty ||
          accountNumber == null ||
          accountNumber.trim().isEmpty) {
        return {
          'status': 422,
          'message':
              'Invalid payment details: ifsc and account_number required for bank_account',
        };
      }
      body.addAll({
        'account_ifsc': ifsc,
        'account_number': accountNumber,
        'account_name': acccountName,
      });
    } else {
      return {
        'status': 422,
        'message': 'Invalid payment details: unknown account_type',
      };
    }

    final url = Uri.parse('${baseUrl}api/v1/users/payment_details');

    try {
      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      final data = response.body.isNotEmpty ? jsonDecode(response.body) : {};

      if (response.statusCode == 200) {
        return {
          'status': 200,
          'message':
              data['message'] ?? 'Invalid VPA.Please enter a valid VPA address',
          'data': data,
        };
      } else if (response.statusCode == 422) {
        return {
          'status': 422,
          'message':
              data['error'] ?? data['message'] ?? 'Invalid payment details',
          'errors': data,
        };
      } else if (response.statusCode == 502) {
        return {'status': 502, 'error': data['error'] ?? 'Unauthorized'};
      } else {
        return {
          'status': response.statusCode,
          'message': data['message'] ?? 'Failed to save payment details',
          'body': data,
        };
      }
    } catch (e) {
      return {
        'status': 500,
        'message': 'Error submitting payment details',
        'error': e.toString(),
      };
    }
  }

  // ------------------ get payment details --------------------
  // created by :- harshal.cryptextechnologies.com
  // purpose :- This is api created for the fetch the payment details
  static Future<Map<String, dynamic>> getPaymentDetails() async {
    final token = await _getAuthToken();
    if (token.isEmpty) {
      return {'status': 401, 'message': 'Authentication token missing'};
    }
    final url = Uri.parse('${baseUrl}api/v1/users/get_payment_details');
    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {
          'status': 200,
          'message': data['message'] ?? 'Payment details fetched',
          'accountType': data['account_type'],
          'accountDetail': data['account_detail'],
        };
      } else {
        return {
          'status': response.statusCode,
          'message': data['message'] ?? 'Failed to fetch payment details',
          'body': data,
        };
      }
    } catch (e) {
      return {
        'status': 500,
        'message': 'Enter your valid payment details',
        'error': e.toString(),
      };
    }
  }

  // ------------------ Helper ------------------
  // Created by :- Harshal.lonare@cryptextechonlogies.com
  // purpose :- this is a helper method to act like background jobs
  // its help to save the auth token, getstoreduserid,

  static Future<String> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token') ?? '';
  }

  static Future<String?> getStoredUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_id');
  }

  static Future<dynamic> _getRequest(Uri url) async {
    try {
      final response = await http
          .get(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) return jsonDecode(response.body);

      if (response.statusCode == 503 || response.statusCode == 500) {
        String msg = 'Service unavailable (${response.statusCode})';
        try {
          final parsed = jsonDecode(response.body);
          if (parsed is Map && parsed['message'] != null)
            msg = parsed['message'];
        } catch (_) {}
        throw ServerMaintenanceException(msg);
      }

      throw Exception('Request failed: ${response.statusCode}');
    } on SocketException {
      rethrow;
    } on http.ClientException catch (e) {
      // http.ClientException often wraps underlying OS errors (Connection refused).
      final msg = e.message ?? e.toString();
      if (msg.contains('Connection refused') ||
          msg.contains('Failed host lookup')) {
        throw SocketException(msg);
      }
      rethrow;
    } on TimeoutException {
      throw TimeoutException('Request timed out');
    }
  }
}

// ------------------ RESPONSE PARSING ------------------
// Created by :- Harshal.lonare@cryptextechonlogies.com
// purpose :- This is like also like helper for the categories page to
// get the data from ongoing, upcommings and the history of the
// fashion and beauty app ..
typedef CategoryResponse = ({
  String result,
  int status,
  String message,
  List<Map<String, dynamic>> ongoingCompetitions,
  List<Map<String, dynamic>> upcomingCompetitions,
  List<Map<String, dynamic>> historyOfCompetitions,
  int totalParticipantsCount,
  int totalVoteCount,
  int totalWinnerCount,
});

CategoryResponse parseCategoryResponse(Map<String, dynamic> json) {
  return (
    result: json['result'] ?? '',
    status: json['status'] ?? 0,
    message: json['message'] ?? '',
    ongoingCompetitions: List<Map<String, dynamic>>.from(
      json['ongoing_competitions'] ?? [],
    ),
    upcomingCompetitions: List<Map<String, dynamic>>.from(
      json['upcoming_competitions'] ?? [],
    ),
    historyOfCompetitions: List<Map<String, dynamic>>.from(
      json['history_of_competitions'] ?? [],
    ),
    totalParticipantsCount: json['total_participants_count'] ?? 0,
    totalVoteCount: json['total_vote_count'] ?? 0,
    totalWinnerCount: json['total_winner_count'] ?? 0,
  );
}
