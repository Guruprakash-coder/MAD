import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

// ===============================================================
// Configuration
// ===============================================================
const String YOUR_COMPUTER_IP = "192.168.29.117"; // Make sure this is up-to-date
const String API_URL = "http://$YOUR_COMPUTER_IP:3000/api";

// ===============================================================
// Main App & Theming
// ===============================================================

void main() {
  runApp(const FitnessApp());
}

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    // --- FINAL CORRECTED Dark Theme (CardTheme has been REMOVED) ---
    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF121212),
      primaryColor: Colors.deepOrange,
      colorScheme: const ColorScheme.dark(
        primary: Colors.deepOrange,
        secondary: Colors.deepOrangeAccent,
        surface: Color(0xFF1E1E1E),
        onSurface: Colors.white,
        background: Color(0xFF121212),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E1E1E),
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2A2A2A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        floatingLabelStyle: const TextStyle(color: Colors.deepOrange),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepOrange,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF1E1E1E),
        selectedItemColor: Colors.deepOrange,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: false,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Colors.deepOrange,
        )
      )
    );

    return MaterialApp(
      title: 'Mad Fitness',
      theme: darkTheme,
      home: AuthCheck(),
    );
  }
}

// ===============================================================
// Authentication Pages (Login/Signup)
// ===============================================================

class AuthCheck extends StatefulWidget {
  @override
  _AuthCheckState createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  String? _userId;

  void _onLoginSuccess(String userId) {
    setState(() {
      _userId = userId;
    });
  }

  void _onLogout() {
    setState(() {
      _userId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_userId != null) {
      return MainScreen(userId: _userId!, onLogout: _onLogout);
    } else {
      return LoginPage(onLoginSuccess: _onLoginSuccess);
    }
  }
}

class LoginPage extends StatefulWidget {
  final Function(String) onLoginSuccess;
  const LoginPage({required this.onLoginSuccess, Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  String _errorMessage = '';
  bool _isLoading = false;

  Future<void> _login() async {
    setState(() { _isLoading = true; _errorMessage = ''; });
    try {
      final response = await http.post(
        Uri.parse('$API_URL/auth/login'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'username': _usernameController.text,
          'password': _passwordController.text,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        widget.onLoginSuccess(data['user']['_id']);
      } else {
        setState(() {
          _errorMessage = 'Invalid username or password.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Could not connect to server.';
      });
    } finally {
        if(mounted) setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.fitness_center, size: 80, color: Colors.deepOrange),
              const SizedBox(height: 20),
              const Text('Welcome Back', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const Text('Log in to continue your fitness journey', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 40),
              TextField(controller: _usernameController, decoration: const InputDecoration(labelText: 'Username')),
              const SizedBox(height: 16),
              TextField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
              const SizedBox(height: 24),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                ElevatedButton(onPressed: _login, child: const Text('Login')),
              if (_errorMessage.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(_errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent)),
              ],
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => SignupPage(onLoginSuccess: widget.onLoginSuccess)));
                },
                child: const Text('Don\'t have an account? Sign Up'),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class SignupPage extends StatefulWidget {
  final Function(String) onLoginSuccess;
  const SignupPage({required this.onLoginSuccess, Key? key}) : super(key: key);

  @override
  _SignupPageState createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
    final _usernameController = TextEditingController();
    final _passwordController = TextEditingController();
    String _errorMessage = '';
    bool _isLoading = false;
    
    Future<void> _signup() async {
        setState(() { _isLoading = true; _errorMessage = ''; });
        try {
            final response = await http.post(
                Uri.parse('$API_URL/auth/register'),
                headers: {'Content-Type': 'application/json; charset=UTF-8'},
                body: jsonEncode({
                    'username': _usernameController.text,
                    'password': _passwordController.text,
                }),
            );
            if (response.statusCode == 201) {
                final data = jsonDecode(response.body);
                widget.onLoginSuccess(data['user']['_id']);
                Navigator.of(context).pop();
            } else {
                 final data = jsonDecode(response.body);
                 setState(() { _errorMessage = data['message'] ?? 'Failed to register.'; });
            }
        } catch (e) {
             setState(() { _errorMessage = 'Could not connect to server.'; });
        } finally {
            if(mounted) setState(() { _isLoading = false; });
        }
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('Create Account')),
            body: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                        const Text('Join Us', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                        const Text('Create an account to get started', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 40),
                        TextField(controller: _usernameController, decoration: const InputDecoration(labelText: 'Username')),
                        const SizedBox(height: 16),
                        TextField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
                        const SizedBox(height: 24),
                        if (_isLoading)
                          const Center(child: CircularProgressIndicator())
                        else
                          ElevatedButton(onPressed: _signup, child: const Text('Sign Up')),
                         if (_errorMessage.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text(_errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent)),
                        ],
                    ],
                ),
            ),
        );
    }
}

// ===============================================================
// Main App Screen (with Bottom Navigation)
// ===============================================================

class MainScreen extends StatefulWidget {
  final String userId;
  final VoidCallback onLogout;
  const MainScreen({required this.userId, required this.onLogout, Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = <Widget>[
      WorkoutListPage(userId: widget.userId),
      NutritionPage(userId: widget.userId),
      ProfilePage(onLogout: widget.onLogout),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: 'Workouts'),
          BottomNavigationBarItem(icon: Icon(Icons.fastfood), label: 'Nutrition'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

// ===============================================================
// Workout Tracking Page
// ===============================================================
class WorkoutListPage extends StatefulWidget {
  final String userId;
  const WorkoutListPage({required this.userId, super.key});

  @override
  State<WorkoutListPage> createState() => _WorkoutListPageState();
}

class _WorkoutListPageState extends State<WorkoutListPage> with AutomaticKeepAliveClientMixin {
  List<dynamic> _workouts = [];
  bool _isLoading = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _fetchWorkouts();
  }

  Future<void> _fetchWorkouts() async {
    try {
      final response = await http.get(Uri.parse('$API_URL/workouts/${widget.userId}'));
      if (response.statusCode == 200) {
        if(mounted) setState(() { _workouts = jsonDecode(response.body); _isLoading = false; });
      } else {
        if(mounted) setState(() { _isLoading = false; });
      }
    } catch (e) {
       if(mounted) setState(() { _isLoading = false; });
    }
  }

  Future<void> _addWorkout(String title, String type, int duration) async {
    try {
      final response = await http.post(
        Uri.parse('$API_URL/workouts'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({ 'userId': widget.userId, 'title': title, 'type': type, 'duration': duration }),
      );
      if (response.statusCode == 201) { _fetchWorkouts(); }
    } catch (e) { /* Handle error */ }
  }

  void _showAddWorkoutDialog() {
    final titleController = TextEditingController();
    final typeController = TextEditingController();
    final durationController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New Workout'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
              TextField(controller: typeController, decoration: const InputDecoration(labelText: 'Type')),
              TextField(controller: durationController, decoration: const InputDecoration(labelText: 'Duration (minutes)'), keyboardType: TextInputType.number),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final title = titleController.text;
                final type = typeController.text;
                final duration = int.tryParse(durationController.text) ?? 0;
                if (title.isNotEmpty && type.isNotEmpty && duration > 0) {
                  _addWorkout(title, type, duration);
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(title: const Text('My Workouts')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
            onRefresh: _fetchWorkouts,
            child: _workouts.isEmpty
            ? const Center(child: Text("No workouts logged yet.", style: TextStyle(color: Colors.grey)))
            : ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: _workouts.length,
                itemBuilder: (context, index) {
                  final workout = _workouts[index];
                  return WorkoutCard(workout: workout);
                },
              ),
          ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddWorkoutDialog,
        tooltip: 'Add Workout',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class WorkoutCard extends StatelessWidget {
  const WorkoutCard({ Key? key, required this.workout }) : super(key: key);
  final Map<String, dynamic> workout;

  @override
  Widget build(BuildContext context){
    final date = DateTime.parse(workout['date']);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(workout['title'] ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.category_outlined, size: 16, color: Colors.grey[400]),
                const SizedBox(width: 8),
                Text(workout['type'], style: TextStyle(color: Colors.grey[400])),
                const Spacer(),
                Icon(Icons.timer_outlined, size: 16, color: Colors.grey[400]),
                const SizedBox(width: 8),
                Text('${workout['duration']} min', style: TextStyle(color: Colors.grey[400])),
              ],
            ),
            const SizedBox(height: 4),
            Text(DateFormat.yMMMd().format(date), style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

// ===============================================================
// Nutrition Tracking Page
// ===============================================================
class NutritionPage extends StatefulWidget {
    final String userId;
    const NutritionPage({required this.userId, super.key});

    @override
    _NutritionPageState createState() => _NutritionPageState();
}

class _NutritionPageState extends State<NutritionPage> with AutomaticKeepAliveClientMixin {
    List<dynamic> _foodLogs = [];
    bool _isLoading = true;
    DateTime _selectedDate = DateTime.now();

    @override
    bool get wantKeepAlive => true;

    @override
    void initState() {
        super.initState();
        _fetchFoodLogs();
    }

    Future<void> _fetchFoodLogs() async {
        if(mounted) setState(() { _isLoading = true; });
        final dateString = DateFormat('yyyy-MM-dd').format(_selectedDate);
        try {
            final response = await http.get(Uri.parse('$API_URL/nutrition/${widget.userId}/$dateString'));
            if (response.statusCode == 200) {
                if(mounted) setState(() { _foodLogs = jsonDecode(response.body); _isLoading = false; });
            } else {
                 if(mounted) setState(() { _isLoading = false; });
            }
        } catch (e) {
            if(mounted) setState(() { _isLoading = false; });
        }
    }

    Future<void> _logFood(Map<String, dynamic> foodItem) async {
        try {
            await http.post(
                Uri.parse('$API_URL/nutrition'),
                headers: {'Content-Type': 'application/json; charset=UTF-8'},
                body: jsonEncode({
                    'userId': widget.userId,
                    'foodName': foodItem['name'],
                    'calories': foodItem['calories'],
                    'protein': foodItem['protein'],
                    'carbs': foodItem['carbs'],
                    'fats': foodItem['fats'],
                    'date': _selectedDate.toIso8601String(),
                }),
            );
            _fetchFoodLogs();
        } catch (e) { /* Handle error */ }
    }
    
    void _showAddFoodDialog() {
        showDialog(
            context: context,
            builder: (context) {
                return FoodSearchDialog(onFoodSelected: (food) {
                    _logFood(food);
                });
            },
        );
    }
    
    void _changeDate(int days) {
        setState(() {
            _selectedDate = _selectedDate.add(Duration(days: days));
        });
        _fetchFoodLogs();
    }

    @override
    Widget build(BuildContext context) {
        super.build(context);
        double totalCalories = 0, totalProtein = 0, totalCarbs = 0, totalFats = 0;
        for (var log in _foodLogs) {
            totalCalories += log['calories'];
            totalProtein += log['protein'];
            totalCarbs += log['carbs'];
            totalFats += log['fats'];
        }

        return Scaffold(
            appBar: AppBar(title: const Text('Daily Nutrition')),
            body: Column(
                children: [
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                                IconButton(icon: const Icon(Icons.arrow_back_ios), onPressed: () => _changeDate(-1)),
                                Text(DateFormat.yMMMd().format(_selectedDate), style: Theme.of(context).textTheme.headlineSmall),
                                IconButton(icon: const Icon(Icons.arrow_forward_ios), onPressed: () => _changeDate(1)),
                            ],
                        ),
                    ),
                    MacroSummaryCard(
                      calories: totalCalories,
                      protein: totalProtein,
                      carbs: totalCarbs,
                      fats: totalFats,
                    ),
                    Expanded(
                        child: _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : _foodLogs.isEmpty
                            ? const Center(child: Text("No food logged for this day.", style: TextStyle(color: Colors.grey)))
                            : ListView.builder(
                                padding: const EdgeInsets.all(8),
                                itemCount: _foodLogs.length,
                                itemBuilder: (context, index) {
                                    final log = _foodLogs[index];
                                    return Card(
                                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      child: ListTile(
                                        title: Text(log['foodName']),
                                        subtitle: Text('P: ${log['protein']}g, C: ${log['carbs']}g, F: ${log['fats']}g'),
                                        trailing: Text('${log['calories']} kcal'),
                                      ),
                                    );
                                },
                            ),
                    ),
                ],
            ),
            floatingActionButton: FloatingActionButton(
                onPressed: _showAddFoodDialog,
                tooltip: 'Log Food',
                child: const Icon(Icons.add),
            ),
        );
    }
}

class MacroSummaryCard extends StatelessWidget {
  final double calories, protein, carbs, fats;
  const MacroSummaryCard({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildMacroColumn(context, "Calories", calories.toStringAsFixed(0), Icons.local_fire_department),
            _buildMacroColumn(context, "Protein", "${protein.toStringAsFixed(1)}g", Icons.restaurant_menu),
            _buildMacroColumn(context, "Carbs", "${carbs.toStringAsFixed(1)}g", Icons.rice_bowl),
            _buildMacroColumn(context, "Fats", "${fats.toStringAsFixed(1)}g", Icons.local_pizza),
          ],
        ),
      ),
    );
  }
   Column _buildMacroColumn(BuildContext context, String title, String value, IconData icon) {
        return Column(
            children: [
                Icon(icon, color: Colors.deepOrange, size: 28),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.titleLarge),
                Text(title, style: Theme.of(context).textTheme.bodySmall),
            ],
        );
    }
}

class FoodSearchDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onFoodSelected;
  const FoodSearchDialog({required this.onFoodSelected, Key? key}) : super(key: key);

  @override
  _FoodSearchDialogState createState() => _FoodSearchDialogState();
}

class _FoodSearchDialogState extends State<FoodSearchDialog> {
  final _searchController = TextEditingController();
  List<dynamic> _searchResults = [];
  bool _isSearching = false;

  Future<void> _searchFood() async {
    if (_searchController.text.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() { _isSearching = true; _searchResults = []; });
    try {
      final response = await http.get(Uri.parse('$API_URL/food/search/${_searchController.text}'));
      if (response.statusCode == 200) {
        if(mounted) setState(() { _searchResults = jsonDecode(response.body); });
      }
    } catch(e) {
      // Handle error
    } finally {
      if(mounted) setState(() { _isSearching = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Search for Food'),
      content: SizedBox(
        width: double.maxFinite,
        height: 300,
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'e.g., "1 large apple"',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _searchFood,
                ),
              ),
              onSubmitted: (_) => _searchFood(),
            ),
            Expanded(
              child: _isSearching 
                ? const Center(child: CircularProgressIndicator())
                : _searchResults.isEmpty
                ? const Center(child: Text('No results found.'))
                : ListView.builder(
                  shrinkWrap: true,
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final food = _searchResults[index];
                    return ListTile(
                      title: Text(food['name']),
                      subtitle: Text('${(food['calories'] as num).toStringAsFixed(0)} kcal'),
                      onTap: () {
                        widget.onFoodSelected(food);
                        Navigator.of(context).pop();
                      },
                    );
                  },
                ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      ],
    );
  }
}

// ===============================================================
// Profile Page
// ===============================================================

class ProfilePage extends StatelessWidget {
    final VoidCallback onLogout;
    const ProfilePage({required this.onLogout, Key? key}) : super(key: key);
    
    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(
              title: const Text('Profile'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: onLogout,
                  tooltip: 'Logout',
                )
              ],
            ),
            body: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      child: Icon(Icons.person, size: 50),
                    ),
                    SizedBox(height: 20),
                    Text("User Profile", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                )
            ),
        );
    }
}