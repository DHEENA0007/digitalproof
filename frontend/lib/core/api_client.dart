import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String baseUrl = 'http://localhost:8000/api';
  late final Dio dio;
  final Function()? onUnauthorized;

  ApiClient({this.onUnauthorized}) {
    dio = Dio(BaseOptions(baseUrl: baseUrl));
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('access_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (e, handler) async {
        if (e.response?.statusCode == 401) {
          final prefs = await SharedPreferences.getInstance();
          final refreshToken = prefs.getString('refresh_token');
          
          if (refreshToken != null) {
            try {
              // Attempt to refresh the token using a fresh Dio instance to avoid interceptor loop
              final response = await Dio(BaseOptions(baseUrl: baseUrl)).post(
                '/accounts/token/refresh/',
                data: {'refresh': refreshToken},
              );
              
              final newAccessToken = response.data['access'];
              await prefs.setString('access_token', newAccessToken);
              
              // Retry the original request
              e.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
              final retryResponse = await dio.fetch(e.requestOptions);
              return handler.resolve(retryResponse);
            } catch (refreshError) {
              // Refresh failed, logout user
              await prefs.remove('access_token');
              await prefs.remove('refresh_token');
              onUnauthorized?.call();
            }
          } else {
            onUnauthorized?.call();
          }
        }
        return handler.next(e);
      },
    ));
  }

  Future<Response> refreshToken(String refresh) async {
    return dio.post('/accounts/token/refresh/', data: {'refresh': refresh});
  }

  // ============ AUTH ============
  Future<Response> login(String username, String password) async {
    return dio.post('/accounts/login/', data: {
      'username': username,
      'password': password,
    });
  }

  Future<Response> register(Map<String, dynamic> data) async {
    return dio.post('/accounts/register/', data: data);
  }

  Future<Response> getUserDetails() async {
    return dio.get('/accounts/me/');
  }

  Future<Response> getProfile() async {
    return dio.get('/accounts/profile/');
  }

  Future<Response> updateProfile(Map<String, dynamic> data) async {
    return dio.put('/accounts/profile/', data: data);
  }

  Future<Response> getPendingOrganizers() async {
    return dio.get('/accounts/admin/pending-organizers/');
  }

  Future<Response> approveOrganizer(int pk) async {
    return dio.patch('/accounts/admin/approve-organizer/$pk/');
  }

  Future<Response> getAllOrganizers() async {
    return dio.get('/accounts/admin/all-organizers/');
  }

  Future<Response> getAllParticipants() async {
    return dio.get('/accounts/admin/all-participants/');
  }

  // ============ EVENTS ============
  Future<Response> getEvents() async {
    return dio.get('/events/events/');
  }

  Future<Response> getEventDetail(int eventId) async {
    return dio.get('/events/events/$eventId/');
  }

  Future<Response> createEvent(Map<String, dynamic> data) async {
    return dio.post('/events/events/', data: data);
  }

  Future<Response> updateEvent(int eventId, Map<String, dynamic> data) async {
    return dio.put('/events/events/$eventId/', data: data);
  }

  Future<Response> deleteEvent(int eventId) async {
    return dio.delete('/events/events/$eventId/');
  }

  // ============ REGISTRATIONS ============
  Future<Response> enrollEvent(int eventId) async {
    return dio.post('/events/registrations/', data: {'event': eventId});
  }

  Future<Response> getRegistrations() async {
    return dio.get('/events/registrations/');
  }

  // ============ CHECK-IN ============
  Future<Response> checkIn(int eventId, String code, double lat, double lon) async {
    return dio.post('/events/checkin/', data: {
      'event_id': eventId,
      'code': code,
      'latitude': lat,
      'longitude': lon,
    });
  }

  // ============ INTERNSHIP STATS ============
  Future<Response> getStats(int eventId) async {
    return dio.get('/events/stats/$eventId/');
  }

  // ============ CODE ROTATION (Organizer) ============
  Future<Response> rotateCode(int eventId) async {
    return dio.post('/events/rotate-code/$eventId/');
  }

  // ============ CERTIFICATES ============
  Future<Response> getCertificates() async {
    return dio.get('/certificates/certificates/');
  }

  Future<Response> verifyCertificate(String certId) async {
    return dio.get('/certificates/verify/$certId/');
  }

  // ============ ATTENDANCE (Organizer) ============
  Future<Response> getAttendance() async {
    return dio.get('/events/registrations/');
  }

  Future<Response> getEventAttendance(int eventId) async {
    return dio.get('/events/attendance/$eventId/');
  }

  // ============ AUDIT LOGS (Organizer) ============
  Future<Response> getAuditLogs() async {
    return dio.get('/certificates/audit-logs/');
  }

  // ============ FRAUD DETECTION (Organizer) ============
  Future<Response> getFraudAlerts(int eventId) async {
    return dio.get('/events/fraud/$eventId/');
  }
}
