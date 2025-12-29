// ============================================================================
// MAIN.DART - Entry Point with API Integration
// ============================================================================
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}
void main() {
  HttpOverrides.global = MyHttpOverrides(); 
  runApp(const MyApp());
  
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ChildProvider(apiService)),
        ChangeNotifierProvider(create: (_) => TrackingProvider(apiService)),
      ],
      child: MaterialApp(
        title: 'Healthcare App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}

// ============================================================================
// API SERVICE
// ============================================================================
class ApiService {
  // FIXED: Updated for Android Emulator
  final baseUrl = "http://10.0.2.2:5109/";

  Map<String, String> get headers => {
        'Content-Type': 'application/json',
      };

  Future<dynamic> get(String endpoint, {Map<String, String>? queryParams}) async {
    try {
      var uri = Uri.parse('$baseUrl$endpoint');
      if (queryParams != null && queryParams.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final response = await http.get(uri, headers: headers);
      return _handleResponse(response);
    } catch (e) {
      throw Exception('GET request failed: $e');
    }
  }

  Future<dynamic> post(String endpoint, {Map<String, dynamic>? body}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('POST request failed: $e');
    }
  }

  Future<dynamic> put(String endpoint, {Map<String, dynamic>? body}) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('PUT request failed: $e');
    }
  }

  Future<dynamic> delete(String endpoint) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('DELETE request failed: $e');
    }
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    } else if (response.statusCode == 404) {
      throw Exception('Resource not found');
    } else if (response.statusCode == 500) {
      throw Exception('Server error');
    } else {
      throw Exception('Request failed with status: ${response.statusCode}');
    }
  }
}

// ============================================================================
// API CONSTANTS
// ============================================================================
class ApiConstants {
  static const String childrenEndpoint = '/children';
  static const String weightsEndpoint = '/weights';
  static const String feedingEndpoint = '/feedings';
  static const String oxygenEndpoint = '/oxygen-levels';
  static const String equipmentEndpoint = '/equipment';
}

// ============================================================================
// THEME & COLORS
// ============================================================================
class AppColors {
  static const Color primary = Color(0xFF2196F3);
  static const Color secondary = Color(0xFF4CAF50);
  static const Color error = Color(0xFFD32F2F);
  static const Color info = Color(0xFF1976D2);
  static const Color warning = Color(0xFFFFA000);
  static const Color textSecondary = Color(0xFF757575);
  static const Color divider = Color(0xFFE0E0E0);
  static const Color textHint = Color(0xFF9E9E9E);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: AppColors.primary,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );
  }

  static TextStyle get heading1 => const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      );

  static TextStyle get heading2 => const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      );

  static TextStyle get heading3 => const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      );

  static TextStyle get bodyLarge => const TextStyle(
        fontSize: 16,
        color: Colors.black87,
      );

  static TextStyle get bodyMedium => const TextStyle(
        fontSize: 14,
        color: AppColors.textSecondary,
      );

  static TextStyle get bodySmall => const TextStyle(
        fontSize: 12,
        color: AppColors.textHint,
      );
}

// ============================================================================
// MODELS
// ============================================================================
class ChildModel {
  final int childId;
  final int userId;
  final String name;
  final DateTime birthDate;

  ChildModel({
    required this.childId,
    required this.userId,
    required this.name,
    required this.birthDate,
  });

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      childId: json['childId'],
      userId: json['userId'],
      name: json['name'],
      birthDate: DateTime.parse(json['birthDate']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'childId': childId,
      'userId': userId,
      'name': name,
      'birthDate': birthDate.toIso8601String().split('T')[0],
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'userId': userId,
      'name': name,
      'birthDate': birthDate.toIso8601String().split('T')[0],
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'name': name,
      'birthDate': birthDate.toIso8601String().split('T')[0],
    };
  }

  int getAgeInMonths() {
    final now = DateTime.now();
    int months = (now.year - birthDate.year) * 12;
    months -= birthDate.month;
    months += now.month;
    return months;
  }

  String getAgeString() {
    final months = getAgeInMonths();
    if (months < 12) {
      return '$months ${months == 1 ? "month" : "months"}';
    } else {
      final years = months ~/ 12;
      final remainingMonths = months % 12;
      if (remainingMonths == 0) {
        return '$years ${years == 1 ? "year" : "years"}';
      }
      return '$years ${years == 1 ? "year" : "years"}, $remainingMonths ${remainingMonths == 1 ? "month" : "months"}';
    }
  }
}

class WeightModel {
  final int? id;
  final int childId;
  final double weightKg;
  final DateTime measuredAt;

  WeightModel({
    this.id,
    required this.childId,
    required this.weightKg,
    required this.measuredAt,
  });

  factory WeightModel.fromJson(Map<String, dynamic> json) {
    return WeightModel(
      id: json['id'],
      childId: json['childId'],
      weightKg: (json['weightKg'] as num).toDouble(),
      measuredAt: DateTime.parse(json['measuredAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'childId': childId,
      'weightKg': weightKg,
      'measuredAt': measuredAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'childId': childId,
      'weightKg': weightKg,
      'measuredAt': measuredAt.toIso8601String(),
    };
  }
}

class FeedingModel {
  final int? id;
  final int childId;
  final String type;
  final double? amountMl;
  final DateTime fedAt;

  FeedingModel({
    this.id,
    required this.childId,
    required this.type,
    this.amountMl,
    required this.fedAt,
  });

  factory FeedingModel.fromJson(Map<String, dynamic> json) {
    return FeedingModel(
      id: json['id'],
      childId: json['childId'],
      type: json['type'],
      amountMl: json['amountMl'] != null ? (json['amountMl'] as num).toDouble() : null,
      fedAt: DateTime.parse(json['fedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'childId': childId,
      'type': type,
      if (amountMl != null) 'amountMl': amountMl,
      'fedAt': fedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'childId': childId,
      'type': type,
      if (amountMl != null) 'amountMl': amountMl,
      'fedAt': fedAt.toIso8601String(),
    };
  }

  String getTypeString() => type == 'breast' ? 'Breast' : 'Bottle';
}

class OxygenModel {
  final int? id;
  final int childId;
  final int spo2;
  final DateTime measuredAt;

  OxygenModel({
    this.id,
    required this.childId,
    required this.spo2,
    required this.measuredAt,
  });

  factory OxygenModel.fromJson(Map<String, dynamic> json) {
    return OxygenModel(
      id: json['id'],
      childId: json['childId'],
      spo2: json['spo2'],
      measuredAt: DateTime.parse(json['measuredAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'childId': childId,
      'spo2': spo2,
      'measuredAt': measuredAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'childId': childId,
      'spo2': spo2,
      'measuredAt': measuredAt.toIso8601String(),
    };
  }

  bool isNormal() => spo2 >= 95 && spo2 <= 100;

  String getStatusString() {
    if (spo2 >= 95) return 'Normal';
    if (spo2 >= 90) return 'Low';
    return 'Critical';
  }
}

class EquipmentModel {
  final int? id;
  final int childId;
  final String name;
  final String? notes;

  EquipmentModel({
    this.id,
    required this.childId,
    required this.name,
    this.notes,
  });

  factory EquipmentModel.fromJson(Map<String, dynamic> json) {
    return EquipmentModel(
      id: json['id'],
      childId: json['childId'],
      name: json['name'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'childId': childId,
      'name': name,
      'notes': notes,
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'childId': childId,
      'name': name,
      'notes': notes,
    };
  }
}


// ============================================================================
// PROVIDERS WITH API INTEGRATION
// ============================================================================
class ChildProvider with ChangeNotifier {
  final ApiService _apiService;
  List<ChildModel> _children = [];
  ChildModel? _selectedChild;
  bool _isLoading = false;
  String? _error;

  ChildProvider(this._apiService) {
    loadChildren(1);
  }

  List<ChildModel> get children => _children;
  ChildModel? get selectedChild => _selectedChild;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  Future<void> loadChildren(int userId) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiService.get(
        '${ApiConstants.childrenEndpoint}/by-user/$userId',
      );
      _children = (response as List).map((json) => ChildModel.fromJson(json)).toList();
      if (_children.isNotEmpty && _selectedChild == null) {
        _selectedChild = _children.first;
      }
    } catch (e) {
      _setError(e.toString());
      print('Error loading children: $e');
    } finally {
      _setLoading(false);
    }
  }

  void selectChild(ChildModel child) {
    _selectedChild = child;
    notifyListeners();
  }

  Future<bool> addChild(String name, DateTime birthDate, int userId) async {
    _setLoading(true);
    _setError(null);
    try {
      final child = ChildModel(
        childId: 0,
        userId: userId,
        name: name,
        birthDate: birthDate,
      );
      final response = await _apiService.post(
        ApiConstants.childrenEndpoint,
        body: child.toCreateJson(),
      );
      final newChild = ChildModel.fromJson(response);
      _children.add(newChild);
      _selectedChild = newChild;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      print('Error adding child: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateChild(int childId, ChildModel child) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiService.put(
        '${ApiConstants.childrenEndpoint}/$childId',
        body: child.toUpdateJson(),
      );
      final updatedChild = ChildModel.fromJson(response);
      final index = _children.indexWhere((c) => c.childId == childId);
      if (index != -1) {
        _children[index] = updatedChild;
        if (_selectedChild?.childId == childId) {
          _selectedChild = updatedChild;
        }
      }
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      print('Error updating child: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteChild(int childId) async {
    _setLoading(true);
    _setError(null);
    try {
      await _apiService.delete('${ApiConstants.childrenEndpoint}/$childId');
      _children.removeWhere((c) => c.childId == childId);
      if (_selectedChild?.childId == childId) {
        _selectedChild = _children.isNotEmpty ? _children.first : null;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      print('Error deleting child: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
}

class TrackingProvider with ChangeNotifier {
  final ApiService _apiService;
  List<WeightModel> _weights = [];
  List<FeedingModel> _feedings = [];
  List<OxygenModel> _oxygenReadings = [];
  List<EquipmentModel> _equipment = [];
  bool _isLoading = false;
  String? _error;

  TrackingProvider(this._apiService);

  List<WeightModel> get weights => _weights;
  List<FeedingModel> get feedings => _feedings;
  List<OxygenModel> get oxygenReadings => _oxygenReadings;
  List<EquipmentModel> get equipment => _equipment;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  Future<void> loadAllData(int childId) async {
    await Future.wait([
      loadWeights(childId),
      loadFeedings(childId),
      loadOxygen(childId),
      loadEquipment(childId),
    ]);
  }

  Future<void> loadWeights(int childId) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiService.get(
        '${ApiConstants.weightsEndpoint}/by-child/$childId',
      );
      _weights = (response as List).map((json) => WeightModel.fromJson(json)).toList();
    } catch (e) {
      _setError(e.toString());
      print('Error loading weights: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addWeight(int childId, double weightKg, DateTime measuredAt) async {
    _setLoading(true);
    _setError(null);
    try {
      final weight = WeightModel(
        childId: childId,
        weightKg: weightKg,
        measuredAt: measuredAt,
      );
      final response = await _apiService.post(
        ApiConstants.weightsEndpoint,
        body: weight.toCreateJson(),
      );
      final newWeight = WeightModel.fromJson(response);
      _weights.insert(0, newWeight);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      print('Error adding weight: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadFeedings(int childId) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiService.get(
        '${ApiConstants.feedingEndpoint}/by-child/$childId',
      );
      _feedings = (response as List).map((json) => FeedingModel.fromJson(json)).toList();
    } catch (e) {
      _setError(e.toString());
      print('Error loading feedings: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addFeeding(int childId, String type, double? amountMl, DateTime fedAt) async {
    _setLoading(true);
    _setError(null);
    try {
      final feeding = FeedingModel(
        childId: childId,
        type: type,
        amountMl: amountMl,
        fedAt: fedAt,
      );
      final response = await _apiService.post(
        ApiConstants.feedingEndpoint,
        body: feeding.toCreateJson(),
      );
      final newFeeding = FeedingModel.fromJson(response);
      _feedings.insert(0, newFeeding);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      print('Error adding feeding: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadOxygen(int childId) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiService.get(
        '${ApiConstants.oxygenEndpoint}/by-child/$childId',
      );
      _oxygenReadings = (response as List).map((json) => OxygenModel.fromJson(json)).toList();
    } catch (e) {
      _setError(e.toString());
      print('Error loading oxygen readings: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addOxygen(int childId, int spo2, DateTime measuredAt) async {
    _setLoading(true);
    _setError(null);
    try {
      final oxygen = OxygenModel(
        childId: childId,
        spo2: spo2,
        measuredAt: measuredAt,
      );
      final response = await _apiService.post(
        ApiConstants.oxygenEndpoint,
        body: oxygen.toCreateJson(),
      );
      final newOxygen = OxygenModel.fromJson(response);
      _oxygenReadings.insert(0, newOxygen);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      print('Error adding oxygen reading: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadEquipment(int childId) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiService.get(
        '${ApiConstants.equipmentEndpoint}/by-child/$childId',
      );
      _equipment = (response as List).map((json) => EquipmentModel.fromJson(json)).toList();
    } catch (e) {
      _setError(e.toString());
      print('Error loading equipment: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addEquipment(int childId, String name, String? notes) async {
    _setLoading(true);
    _setError(null);
    try {
      final equipment = EquipmentModel(
        childId: childId,
        name: name,
        notes: notes,
      );
      final response = await _apiService.post(
        ApiConstants.equipmentEndpoint,
        body: equipment.toCreateJson(),
      );
      final newEquipment = EquipmentModel.fromJson(response);
      _equipment.add(newEquipment);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      print('Error adding equipment: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteEquipment(int equipmentId) async {
    _setLoading(true);
    _setError(null);
    try {
      await _apiService.delete('${ApiConstants.equipmentEndpoint}/$equipmentId');
      _equipment.removeWhere((e) => e.id == equipmentId);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      print('Error deleting equipment: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void clearData() {
    _weights = [];
    _feedings = [];
    _oxygenReadings = [];
    _equipment = [];
    _error = null;
    notifyListeners();
  }
}

// ============================================================================
// SPLASH SCREEN
// ============================================================================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainNavigation()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scaleAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.favorite, size: 60, color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    Text('Healthcare', style: AppTheme.heading1.copyWith(color: Colors.white, fontSize: 32)),
                    const SizedBox(height: 8),
                    Text('Caring for Your Little Ones', style: AppTheme.bodyLarge.copyWith(color: Colors.white70)),
                  ],
                ),
              ),
              const SizedBox(height: 60),
              FadeTransition(
                opacity: _fadeAnimation,
                child: const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// MAIN NAVIGATION
// ============================================================================
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const TrackingScreen(),
    const ResourcesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Tracking'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Resources'),
        ],
      ),
    );
  }
}

// ============================================================================
// HOME SCREEN
// ============================================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final childProvider = context.read<ChildProvider>();
      final trackingProvider = context.read<TrackingProvider>();
      if (childProvider.selectedChild != null) {
        trackingProvider.loadAllData(childProvider.selectedChild!.childId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<ChildProvider>(
          builder: (context, childProvider, _) {
            if (childProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (childProvider.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                    const SizedBox(height: 16),
                    Text('Error: ${childProvider.error}', style: AppTheme.bodyLarge),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => childProvider.loadChildren(1),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final child = childProvider.selectedChild;
            if (child == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.child_care, size: 64, color: AppColors.textHint),
                    const SizedBox(height: 16),
                    Text('No children found', style: AppTheme.heading2),
                    const SizedBox(height: 8),
                    Text('Add a child to get started', style: AppTheme.bodyMedium),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => _showAddChildDialog(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Child'),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                await childProvider.loadChildren(1);
                await context.read<TrackingProvider>().loadAllData(child.childId);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, childProvider),
                    const SizedBox(height: 24),
                    _buildQuickStats(context, child.childId),
                    const SizedBox(height: 24),
                    _buildQuickActions(context, child.childId),
                    const SizedBox(height: 24),
                    _buildRecentActivity(context),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }


Widget _buildHeader(BuildContext context, ChildProvider provider) {
    final child = provider.selectedChild;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome Back!', style: AppTheme.bodyMedium.copyWith(color: Colors.white70)),
                  const SizedBox(height: 4),
                  Text(
                    child?.name ?? 'No Child Selected',
                    style: AppTheme.heading1.copyWith(color: Colors.white),
                  ),
                  if (child != null)
                    Text(
                      child.getAgeString(),
                      style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
                    ),
                ],
              ),
              PopupMenuButton<ChildModel>(
                icon: const Icon(Icons.person, color: Colors.white, size: 32),
                onSelected: (selectedChild) {
                  provider.selectChild(selectedChild);
                  context.read<TrackingProvider>().loadAllData(selectedChild.childId);
                },
                itemBuilder: (context) => provider.children.map((child) {
                  return PopupMenuItem(
                    value: child,
                    child: Text(child.name),
                  );
                }).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context, int childId) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick Stats', style: AppTheme.heading2),
          const SizedBox(height: 12),
          Consumer<TrackingProvider>(
            builder: (context, tracking, _) {
              if (tracking.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              final latestWeight = tracking.weights.isNotEmpty ? tracking.weights.first : null;
              final latestOxygen = tracking.oxygenReadings.isNotEmpty ? tracking.oxygenReadings.first : null;
              final todayFeedings = tracking.feedings.where((f) {
                final today = DateTime.now();
                return f.fedAt.day == today.day && f.fedAt.month == today.month && f.fedAt.year == today.year;
              }).length;

              return Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Weight',
                      latestWeight != null ? '${latestWeight.weightKg.toStringAsFixed(1)} kg' : 'N/A',
                      Icons.monitor_weight,
                      AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'SpO2',
                      latestOxygen != null ? '${latestOxygen.spo2}%' : 'N/A',
                      Icons.favorite,
                      AppColors.error,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Feedings',
                      '$todayFeedings today',
                      Icons.restaurant,
                      AppColors.secondary,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(value, style: AppTheme.heading3.copyWith(fontSize: 16)),
          Text(title, style: AppTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, int childId) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick Actions', style: AppTheme.heading2),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  context,
                  'Add Weight',
                  Icons.monitor_weight,
                  AppColors.primary,
                  () => _showAddWeightDialog(context, childId),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  context,
                  'Add Feeding',
                  Icons.restaurant,
                  AppColors.secondary,
                  () => _showAddFeedingDialog(context, childId),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  context,
                  'Add Oxygen',
                  Icons.favorite,
                  AppColors.error,
                  () => _showAddOxygenDialog(context, childId),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  context,
                  'Add Child',
                  Icons.person_add,
                  AppColors.warning,
                  () => _showAddChildDialog(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent Activity', style: AppTheme.heading2),
          const SizedBox(height: 12),
          Consumer<TrackingProvider>(
            builder: (context, tracking, _) {
              if (tracking.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              final activities = <Map<String, dynamic>>[];

              for (var w in tracking.weights.take(2)) {
                activities.add({
                  'title': 'Weight recorded',
                  'value': '${w.weightKg.toStringAsFixed(1)} kg',
                  'time': w.measuredAt,
                  'icon': Icons.monitor_weight,
                  'color': AppColors.primary,
                });
              }

              for (var f in tracking.feedings.take(2)) {
                activities.add({
                  'title': '${f.getTypeString()} feeding',
                  'value': f.amountMl != null ? '${f.amountMl!.toInt()} ml' : '',
                  'time': f.fedAt,
                  'icon': Icons.restaurant,
                  'color': AppColors.secondary,
                });
              }

              for (var o in tracking.oxygenReadings.take(2)) {
                activities.add({
                  'title': 'Oxygen reading',
                  'value': '${o.spo2}%',
                  'time': o.measuredAt,
                  'icon': Icons.favorite,
                  'color': AppColors.error,
                });
              }

              activities.sort((a, b) => (b['time'] as DateTime).compareTo(a['time'] as DateTime));

              if (activities.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text('No activity yet', style: AppTheme.bodyMedium),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: activities.take(5).length,
                itemBuilder: (context, index) {
                  final activity = activities[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: activity['color'].withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(activity['icon'], color: activity['color'], size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(activity['title'], style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                              if (activity['value'].isNotEmpty)
                                Text(activity['value'], style: AppTheme.bodySmall),
                            ],
                          ),
                        ),
                        Text(_getTimeAgo(activity['time']), style: AppTheme.bodySmall),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  void _showAddWeightDialog(BuildContext context, int childId) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Weight'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Weight (kg)',
            hintText: 'Enter weight',
            suffixText: 'kg',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final weight = double.tryParse(controller.text);
              if (weight != null && weight > 0 && weight < 50) {
                final success = await context.read<TrackingProvider>().addWeight(
                      childId,
                      weight,
                      DateTime.now(),
                    );
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? 'Weight added successfully' : 'Failed to add weight'),
                      backgroundColor: success ? AppColors.secondary : AppColors.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddFeedingDialog(BuildContext context, int childId) {
    String type = 'breast';
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Feeding'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: const [
                  DropdownMenuItem(value: 'breast', child: Text('Breast')),
                  DropdownMenuItem(value: 'bottle', child: Text('Bottle')),
                ],
                onChanged: (val) => setState(() => type = val!),
              ),
              if (type == 'bottle') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Amount (ml)',
                    hintText: 'Enter amount',
                    suffixText: 'ml',
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final amount = type == 'bottle' ? double.tryParse(controller.text) : null;
                if (type == 'breast' || (type == 'bottle' && amount != null)) {
                  final success = await context.read<TrackingProvider>().addFeeding(
                        childId,
                        type,
                        amount,
                        DateTime.now(),
                      );
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(success ? 'Feeding added successfully' : 'Failed to add feeding'),
                        backgroundColor: success ? AppColors.secondary : AppColors.error,
                      ),
                    );
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddOxygenDialog(BuildContext context, int childId) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Oxygen Reading'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'SpO2 (%)',
            hintText: 'Enter oxygen level',
            suffixText: '%',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final spo2 = int.tryParse(controller.text);
              if (spo2 != null && spo2 >= 0 && spo2 <= 100) {
                final success = await context.read<TrackingProvider>().addOxygen(
                      childId,
                      spo2,
                      DateTime.now(),
                    );
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? 'Oxygen reading added successfully' : 'Failed to add oxygen reading'),
                      backgroundColor: success ? AppColors.secondary : AppColors.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddChildDialog(BuildContext context) {
    final nameController = TextEditingController();
    DateTime selectedDate = DateTime.now().subtract(const Duration(days: 365));
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Child'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'Enter child\'s name',
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2015),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setState(() => selectedDate = picked);
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Date of Birth'),
                  child: Text('${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty) {
                  final success = await context.read<ChildProvider>().addChild(
                        nameController.text,
                        selectedDate,
                        1,
                      );
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(success ? 'Child added successfully' : 'Failed to add child'),
                        backgroundColor: success ? AppColors.secondary : AppColors.error,
                      ),
                    );
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// TRACKING SCREEN
// ============================================================================
class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tracking', style: AppTheme.heading1),
                      const SizedBox(height: 4),
                      Text('Monitor your child\'s health', style: AppTheme.bodyMedium),
                    ],
                  ),
                  Consumer<ChildProvider>(
                    builder: (context, provider, _) {
                      final child = provider.selectedChild;
                      if (child == null) return const SizedBox();
                      return IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: () {
                          context.read<TrackingProvider>().loadAllData(child.childId);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.textSecondary,
                tabs: const [
                  Tab(text: 'Weight'),
                  Tab(text: 'Feeding'),
                  Tab(text: 'Oxygen'),
                  Tab(text: 'Equipment'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildWeightTab(),
                  _buildFeedingTab(),
                  _buildOxygenTab(),
                  _buildEquipmentTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightTab() {
    return Consumer<TrackingProvider>(
      builder: (context, tracking, _) {
        if (tracking.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (tracking.weights.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.monitor_weight, size: 64, color: AppColors.textHint),
                const SizedBox(height: 16),
                Text('No weight records', style: AppTheme.bodyLarge),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tracking.weights.length,
          itemBuilder: (context, index) {
            final weight = tracking.weights[index];
            return _buildListItem(
              Icons.monitor_weight,
              AppColors.primary,
              '${weight.weightKg.toStringAsFixed(1)} kg',
              _formatDate(weight.measuredAt),
            );
          },
        );
      },
    );
  }

  Widget _buildFeedingTab() {
    return Consumer<TrackingProvider>(
      builder: (context, tracking, _) {
        if (tracking.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (tracking.feedings.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.restaurant, size: 64, color: AppColors.textHint),
                const SizedBox(height: 16),
                Text('No feeding records', style: AppTheme.bodyLarge),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tracking.feedings.length,
          itemBuilder: (context, index) {
            final feeding = tracking.feedings[index];
            return _buildListItem(
              Icons.restaurant,
              AppColors.secondary,
              feeding.type == 'breast' ? 'Breast' : 'Bottle - ${feeding.amountMl?.toInt() ?? 0}ml',
              _formatDate(feeding.fedAt),
            );
          },
        );
      },
    );
  }

  Widget _buildOxygenTab() {
    return Consumer<TrackingProvider>(
      builder: (context, tracking, _) {
        if (tracking.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (tracking.oxygenReadings.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.favorite, size: 64, color: AppColors.textHint),
                const SizedBox(height: 16),
                Text('No oxygen readings', style: AppTheme.bodyLarge),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tracking.oxygenReadings.length,
          itemBuilder: (context, index) {
            final oxygen = tracking.oxygenReadings[index];
            return _buildListItem(
              Icons.favorite,
              oxygen.isNormal() ? AppColors.secondary : AppColors.error,
              'SpO2: ${oxygen.spo2}% - ${oxygen.getStatusString()}',
              _formatDate(oxygen.measuredAt),
            );
          },
        );
      },
    );
  }

  Widget _buildEquipmentTab() {
    return Consumer<TrackingProvider>(
      builder: (context, tracking, _) {
        if (tracking.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (tracking.equipment.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.medical_services, size: 64, color: AppColors.textHint),
                const SizedBox(height: 16),
                Text('No equipment added', style: AppTheme.bodyLarge),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tracking.equipment.length,
          itemBuilder: (context, index) {
            final equipment = tracking.equipment[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.medical_services, color: AppColors.warning, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(equipment.name, style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                        if (equipment.notes != null && equipment.notes!.isNotEmpty)
                          Text(equipment.notes!, style: AppTheme.bodySmall),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: AppColors.error, size: 20),
                    onPressed: () async {
                      if (equipment.id != null) {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Delete Equipment'),
                            content: Text('Are you sure you want to delete ${equipment.name}?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true && context.mounted) {
                          final success = await tracking.deleteEquipment(equipment.id!);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(success ? 'Equipment deleted' : 'Failed to delete equipment'),
                                backgroundColor: success ? AppColors.secondary : AppColors.error,
                              ),
                            );
                          }
                        }
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildListItem(IconData icon, Color color, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                Text(subtitle, style: AppTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        return '${diff.inMinutes} minutes ago';
      }
      return '${diff.inHours} hours ago';
    }
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays} days ago';
  }
}


// ============================================================================
// RESOURCES SCREEN
// ============================================================================
class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Resources', style: AppTheme.heading1.copyWith(color: Colors.white)),
                  const SizedBox(height: 4),
                  Text('Educational content & guides', style: AppTheme.bodyMedium.copyWith(color: Colors.white70)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildResourceCard(
                    'Understanding CHD',
                    'A comprehensive guide to congenital heart disease',
                    Icons.favorite,
                    AppColors.error,
                  ),
                  _buildResourceCard(
                    'Nutrition Guidelines',
                    'Expert recommendations for a heart-healthy diet',
                    Icons.restaurant,
                    AppColors.secondary,
                  ),
                  _buildResourceCard(
                    'Care Tips',
                    'Essential tips for daily care and monitoring',
                    Icons.medical_services,
                    AppColors.primary,
                  ),
                  _buildResourceCard(
                    'Emergency Info',
                    'Important contacts and emergency procedures',
                    Icons.emergency,
                    AppColors.warning,
                  ),
                  _buildResourceCard(
                    'Development Milestones',
                    'Track your child\'s growth and development',
                    Icons.child_care,
                    AppColors.info,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResourceCard(String title, String description, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.heading3),
                const SizedBox(height: 4),
                Text(description, style: AppTheme.bodyMedium),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textHint),
        ],
      ),
    );
  }
}