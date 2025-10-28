import 'package:flutter/material.dart';
import 'dart:ui';
import 'user_store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final List<Map<String, String>> allQuizzes = [
    {
      "title": "General Knowledge",
      "description": "Test your everyday facts and trivia.",
      "difficulty": "Easy",
    },
    {
      "title": "Science & Nature",
      "description": "Explore biology, physics, and the natural world.",
      "difficulty": "Medium",
    },
    {
      "title": "History",
      "description": "Challenge your knowledge of historical events.",
      "difficulty": "Hard",
    },
    {
      "title": "Python Basics",
      "description": "Beginner-level Python programming quiz.",
      "difficulty": "Easy",
    },
    {
      "title": "Logical Reasoning",
      "description": "Sharpen your problem-solving and logic skills.",
      "difficulty": "Medium",
    },
    {
      "title": "Indian Culture",
      "description": "Test your knowledge of Indian traditions and history.",
      "difficulty": "Hard",
    },
    {
      "title": "Logical Reasoning",
      "description": "Sharpen your problem-solving and logic skills.",
      "difficulty": "Medium",
    },
    {
      "title": "World Capitals",
      "description": "Identify the capitals of countries around the world.",
      "difficulty": "Hard",
    },
    {
      "title": "Computer Fundamentals",
      "description": "Basics of computer science and IT.",
      "difficulty": "Easy",
    },
    {
      "title": "Movies & TV Shows",
      "description": "Test your knowledge of popular films and series.",
      "difficulty": "Medium",
    },
    {
      "title": "Advanced Java",
      "description": "Deep dive into Java programming concepts.",
      "difficulty": "Hard",
    },

  ];

  List<Map<String, String>> filteredQuizzes = [];
  final TextEditingController searchController = TextEditingController();
  String userName = "";

  late AnimationController _animationController;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    filteredQuizzes = allQuizzes;
    _loadUser();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _fadeIn = CurvedAnimation(parent: _animationController, curve: Curves.easeIn);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _loadUser() async {
    final user = await UserStore.getUser();
    setState(() {
      userName = user['name'] ?? '';
    });
  }

  void filterQuizzes(String query) {
    final lowerQuery = query.toLowerCase();
    setState(() {
      filteredQuizzes = allQuizzes.where((quiz) {
        final title = quiz["title"]!.toLowerCase();
        final description = quiz["description"]!.toLowerCase();
        return title.contains(lowerQuery) || description.contains(lowerQuery);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF0F2027);
    const Color secondaryColor = Color(0xFF2C5364);
    const Color accentColor = Color(0xFF00C9A7);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          "Quiz Master",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white),
            tooltip: "Profile",
            onPressed: () => Navigator.pushNamed(context, "/profile"),
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            tooltip: "Settings",
            onPressed: () => Navigator.pushNamed(context, "/settings"),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [primaryColor, secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Greeting
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "👋 Hello, $userName",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: searchController,
                  onChanged: filterQuizzes,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Search quizzes...",
                    hintStyle: const TextStyle(color: Colors.black),
                    prefixIcon: const Icon(Icons.search, color: Colors.black),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Quiz List
              Expanded(
                child: FadeTransition(
                  opacity: _fadeIn,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredQuizzes.length,
                    itemBuilder: (context, index) {
                      final quiz = filteredQuizzes[index];
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 12),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withOpacity(0.2)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  quiz["title"]!,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  quiz["description"]!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.white70,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: quiz["difficulty"] == "Easy"
                                            ? Colors.greenAccent
                                            : quiz["difficulty"] == "Medium"
                                                ? Colors.orangeAccent
                                                : Colors.redAccent,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        quiz["difficulty"]!,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          "/quiz_detail",
                                          arguments: quiz,
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: accentColor,
                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: const Text(
                                        "Start Quiz",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
