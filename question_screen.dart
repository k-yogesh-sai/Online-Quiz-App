import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'user_store.dart';

class QuestionScreen extends StatefulWidget {
  final Map<String, dynamic> quizData;

  const QuestionScreen({super.key, required this.quizData});

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;
  int score = 0;
  int timeLeft = 120; // 2 minutes
  Timer? timer;
  Map<int, String> selectedAnswers = {};
  List<Map<String, dynamic>> questions = [];

  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;

  bool _nextFromRight = true;

  final Map<String, List<Map<String, dynamic>>> quizBank = {
    "General Knowledge": [
      {
        "question": "What is the capital of India?",
        "options": ["Mumbai", "Delhi", "Kolkata", "Chennai"],
        "answer": "Delhi",
      },
      {
        "question": "Which is the largest ocean?",
        "options": ["Atlantic", "Indian", "Arctic", "Pacific"],
        "answer": "Pacific",
      },
      {
        "question": "Which country gifted the Statue of Liberty to the USA?",
        "options": ["France", "UK", "Germany", "Italy"],
        "answer": "France",
      },
      {
        "question": "How many continents are there?",
        "options": ["5", "6", "7", "8"],
        "answer": "7",
      },
      {
        "question": "Which planet is known as the Red Planet?",
        "options": ["Earth", "Mars", "Jupiter", "Venus"],
        "answer": "Mars",
      },
      {
        "question": "Who invented the telephone?",
        "options": ["Edison", "Newton", "Bell", "Tesla"],
        "answer": "Bell",
      },
      {
        "question": "Which gas do plants absorb?",
        "options": ["Oxygen", "Carbon Dioxide", "Nitrogen", "Hydrogen"],
        "answer": "Carbon Dioxide",
      },
      {
        "question": "Which is the longest river in the world?",
        "options": ["Amazon", "Nile", "Yangtze", "Ganges"],
        "answer": "Nile",
      },
      {
        "question": "Which is the smallest continent?",
        "options": ["Europe", "Australia", "Antarctica", "South America"],
        "answer": "Australia",
      },
      {
        "question": "Which country is known as the Land of Rising Sun?",
        "options": ["China", "Japan", "Thailand", "South Korea"],
        "answer": "Japan",
      },
    ],

    // ✅ Science & Nature
    "Science & Nature": [
      {
        "question": "What is H2O commonly known as?",
        "options": ["Oxygen", "Hydrogen", "Water", "Salt"],
        "answer": "Water",
      },
      {
        "question": "What gas do humans exhale?",
        "options": ["Oxygen", "Carbon Dioxide", "Nitrogen", "Hydrogen"],
        "answer": "Carbon Dioxide",
      },
      {
        "question": "Which planet has the most moons?",
        "options": ["Earth", "Mars", "Jupiter", "Venus"],
        "answer": "Jupiter",
      },
      {
        "question": "What part of the plant conducts photosynthesis?",
        "options": ["Stem", "Root", "Leaf", "Flower"],
        "answer": "Leaf",
      },
      {
        "question": "What is the hardest natural substance on Earth?",
        "options": ["Gold", "Iron", "Diamond", "Silver"],
        "answer": "Diamond",
      },
      {
        "question": "What vitamin do we get from sunlight?",
        "options": ["A", "B", "C", "D"],
        "answer": "D",
      },
      {
        "question": "What is the boiling point of water?",
        "options": ["100°C", "90°C", "80°C", "120°C"],
        "answer": "100°C",
      },
      {
        "question": "What gas makes up most of the Earth's atmosphere?",
        "options": ["Oxygen", "Nitrogen", "Carbon Dioxide", "Helium"],
        "answer": "Nitrogen",
      },
      {
        "question": "Which organ pumps blood in humans?",
        "options": ["Liver", "Lungs", "Heart", "Kidneys"],
        "answer": "Heart",
      },
      {
        "question": "What is the chemical symbol for sodium?",
        "options": ["So", "Sd", "Na", "Sn"],
        "answer": "Na",
      },
    ],

    // ✅ History
    "History": [
      {
        "question": "Who was the first President of the USA?",
        "options": ["Lincoln", "Washington", "Adams", "Jefferson"],
        "answer": "Washington",
      },
      {
        "question": "In which year did World War II end?",
        "options": ["1945", "1939", "1950", "1918"],
        "answer": "1945",
      },
      {
        "question": "Who discovered America?",
        "options": ["Magellan", "Columbus", "Cook", "Vasco da Gama"],
        "answer": "Columbus",
      },
      {
        "question": "Where did the Industrial Revolution begin?",
        "options": ["France", "USA", "Germany", "Britain"],
        "answer": "Britain",
      },
      {
        "question": "Who was known as the Iron Man of India?",
        "options": ["Nehru", "Patel", "Gandhi", "Bose"],
        "answer": "Patel",
      },
      {
        "question": "Who was the first woman Prime Minister of India?",
        "options": [
          "Indira Gandhi",
          "Sarojini Naidu",
          "Sonia Gandhi",
          "Pratibha Patil",
        ],
        "answer": "Indira Gandhi",
      },
      {
        "question": "What year did India gain independence?",
        "options": ["1945", "1947", "1950", "1935"],
        "answer": "1947",
      },
      {
        "question": "Who was the founder of the Mughal Empire?",
        "options": ["Akbar", "Aurangzeb", "Babur", "Shah Jahan"],
        "answer": "Babur",
      },
      {
        "question": "Where were the Olympic Games first held?",
        "options": ["Rome", "Athens", "Paris", "London"],
        "answer": "Athens",
      },
      {
        "question": "Who wrote the Indian National Anthem?",
        "options": ["Tagore", "Gandhi", "Tilak", "Bose"],
        "answer": "Tagore",
      },
    ],

    // ✅ Python Basics (already added)
    "Python Basics": [
      {
        "question": "What does 'len()' do in Python?",
        "options": ["Length", "Loop", "List", "Load"],
        "answer": "Length",
      },
      {
        "question": "Which symbol is used for comments?",
        "options": ["//", "#", "/* */", "--"],
        "answer": "#",
      },
      {
        "question": "What is the output of 2 ** 3?",
        "options": ["6", "8", "9", "5"],
        "answer": "8",
      },
      {
        "question": "Which keyword is used to define a function?",
        "options": ["func", "define", "def", "function"],
        "answer": "def",
      },
      {
        "question": "Which data type is immutable?",
        "options": ["List", "Set", "Dictionary", "Tuple"],
        "answer": "Tuple",
      },
      {
        "question": "What is the index of first element in a list?",
        "options": ["0", "1", "-1", "None"],
        "answer": "0",
      },
      {
        "question": "Which loop is used to iterate over a sequence?",
        "options": ["for", "while", "do-while", "loop"],
        "answer": "for",
      },
      {
        "question": "What does 'break' do in a loop?",
        "options": ["Skips iteration", "Ends loop", "Repeats loop", "None"],
        "answer": "Ends loop",
      },
      {
        "question": "Which method adds an item to a list?",
        "options": ["add()", "append()", "insert()", "push()"],
        "answer": "append()",
      },
      {
        "question": "What is the output of type(5)?",
        "options": ["int", "<class 'int'>", "integer", "number"],
        "answer": "<class 'int'>",
      },
    ],

    // ✅ Indian Culture
    "Indian Culture": [
      {
        "question": "Which festival is known as the Festival of Lights?",
        "options": ["Holi", "Diwali", "Eid", "Pongal"],
        "answer": "Diwali",
      },
      {
        "question": "Bharatanatyam is a dance form from which state?",
        "options": ["Tamil Nadu", "Kerala", "Odisha", "Punjab"],
        "answer": "Tamil Nadu",
      },
      {
        "question": "What is the national flower of India?",
        "options": ["Lotus", "Rose", "Lily", "Jasmine"],
        "answer": "Lotus",
      },
      {
        "question": "In which city is the Taj Mahal located?",
        "options": ["Delhi", "Agra", "Jaipur", "Mumbai"],
        "answer": "Agra",
      },
      {
        "question": "Which Indian festival celebrates colors?",
        "options": ["Diwali", "Holi", "Navratri", "Pongal"],
        "answer": "Holi",
      },
      {
        "question": "Who wrote the Ramayana?",
        "options": ["Valmiki", "Vyasa", "Kalidasa", "Tulsidas"],
        "answer": "Valmiki",
      },
      {
        "question": "Where is the Sun Temple located?",
        "options": ["Konark", "Madurai", "Puri", "Kashi"],
        "answer": "Konark",
      },
      {
        "question": "Which Indian classical music uses ragas?",
        "options": ["Carnatic", "Western", "Pop", "Jazz"],
        "answer": "Carnatic",
      },
      {
        "question": "Which city is famous for Charminar?",
        "options": ["Delhi", "Hyderabad", "Mumbai", "Chennai"],
        "answer": "Hyderabad",
      },
      {
        "question": "Which Indian state is known for Bihu festival?",
        "options": ["Assam", "Kerala", "Punjab", "Gujarat"],
        "answer": "Assam",
      },
    ],

    // ✅ Logical Reasoning
    "Logical Reasoning": [
      {
        "question": "If A=1, B=2, what is C?",
        "options": ["1", "2", "3", "4"],
        "answer": "3",
      },
      {
        "question": "Find the odd one: 2, 4, 8, 10",
        "options": ["2", "4", "8", "10"],
        "answer": "10",
      },
      {
        "question": "Which number comes next: 2, 4, 8, 16, ?",
        "options": ["18", "20", "24", "32"],
        "answer": "32",
      },
      {
        "question": "If CAT = 24, then DOG = ?",
        "options": ["26", "28", "30", "32"],
        "answer": "26",
      },
      {
        "question": "If 5x=20, then x=?",
        "options": ["2", "3", "4", "5"],
        "answer": "4",
      },
      {
        "question": "What comes after Z in alphabets?",
        "options": ["A", "AA", "ZZ", "None"],
        "answer": "AA",
      },
      {
        "question": "Which shape has 4 equal sides?",
        "options": ["Circle", "Triangle", "Square", "Rectangle"],
        "answer": "Square",
      },
      {
        "question": "If today is Monday, what will be after 3 days?",
        "options": ["Tuesday", "Friday", "Thursday", "Wednesday"],
        "answer": "Thursday",
      },
      {
        "question": "Which is heavier: 1 kg iron or 1 kg cotton?",
        "options": ["Iron", "Cotton", "Equal", "None"],
        "answer": "Equal",
      },
      {
        "question": "Find the missing number: 3, 6, 12, 24, ?",
        "options": ["36", "48", "60", "72"],
        "answer": "48",
      },
    ],

    // ✅ World Capitals
    "World Capitals": [
      {
        "question": "Capital of France?",
        "options": ["Paris", "Rome", "Berlin", "Madrid"],
        "answer": "Paris",
      },
      {
        "question": "Capital of Japan?",
        "options": ["Seoul", "Beijing", "Tokyo", "Osaka"],
        "answer": "Tokyo",
      },
      {
        "question": "Capital of Australia?",
        "options": ["Sydney", "Melbourne", "Canberra", "Perth"],
        "answer": "Canberra",
      },
      {
        "question": "Capital of Italy?",
        "options": ["Rome", "Venice", "Milan", "Naples"],
        "answer": "Rome",
      },
      {
        "question": "Capital of USA?",
        "options": ["New York", "Washington D.C.", "Los Angeles", "Boston"],
        "answer": "Washington D.C.",
      },
      {
        "question": "Capital of Canada?",
        "options": ["Toronto", "Vancouver", "Ottawa", "Montreal"],
        "answer": "Ottawa",
      },
      {
        "question": "Capital of China?",
        "options": ["Shanghai", "Beijing", "Shenzhen", "Hong Kong"],
        "answer": "Beijing",
      },
      {
        "question": "Capital of Brazil?",
        "options": ["Rio", "São Paulo", "Brasília", "Salvador"],
        "answer": "Brasília",
      },
      {
        "question": "Capital of Russia?",
        "options": ["Moscow", "St. Petersburg", "Kazan", "Sochi"],
        "answer": "Moscow",
      },
      {
        "question": "Capital of South Africa?",
        "options": ["Cape Town", "Pretoria", "Durban", "Johannesburg"],
        "answer": "Pretoria",
      },
    ],

    // ✅ Computer Fundamentals
    "Computer Fundamentals": [
      {
        "question": "CPU stands for?",
        "options": [
          "Central Processing Unit",
          "Computer Power Unit",
          "Control Process Unit",
          "Central Power Utility",
        ],
        "answer": "Central Processing Unit",
      },
      {
        "question": "Which device is used for input?",
        "options": ["Monitor", "Keyboard", "Printer", "Speaker"],
        "answer": "Keyboard",
      },
      {
        "question": "Which memory is volatile?",
        "options": ["ROM", "RAM", "Cache", "SSD"],
        "answer": "RAM",
      },
      {
        "question": "Which one is an operating system?",
        "options": ["Python", "Windows", "Google", "HTML"],
        "answer": "Windows",
      },
      {
        "question": "Binary code uses which digits?",
        "options": ["0 and 1", "1 and 2", "2 and 3", "3 and 4"],
        "answer": "0 and 1",
      },
      {
        "question": "Which part of computer stores data permanently?",
        "options": ["RAM", "ROM", "Cache", "Hard Disk"],
        "answer": "Hard Disk",
      },
      {
        "question": "Which device displays output?",
        "options": ["Mouse", "Keyboard", "Monitor", "Scanner"],
        "answer": "Monitor",
      },
      {
        "question": "What is the brain of the computer?",
        "options": ["Keyboard", "Mouse", "CPU", "Monitor"],
        "answer": "CPU",
      },
      {
        "question": "What is the full form of HTML?",
        "options": [
          "Hyper Text Markup Language",
          "High Tech Modern Language",
          "Hyperlink Text Mode Language",
          "None",
        ],
        "answer": "Hyper Text Markup Language",
      },
      {
        "question": "Which is the first generation of computers?",
        "options": ["Vacuum Tubes", "Transistors", "ICs", "Microprocessors"],
        "answer": "Vacuum Tubes",
      },
    ],

    // ✅ Movies & Entertainment
    "Movies & Entertainment": [
      {
        "question": "Who is known as King Khan?",
        "options": [
          "Salman Khan",
          "Aamir Khan",
          "Shah Rukh Khan",
          "Saif Ali Khan",
        ],
        "answer": "Shah Rukh Khan",
      },
      {
        "question": "Which movie won Best Picture at Oscars 2023?",
        "options": [
          "Avatar 2",
          "Everything Everywhere All at Once",
          "Top Gun",
          "The Batman",
        ],
        "answer": "Everything Everywhere All at Once",
      },
      {
        "question": "Which Indian movie won an Oscar for Best Song?",
        "options": ["RRR", "Lagaan", "Slumdog Millionaire", "Gully Boy"],
        "answer": "RRR",
      },
      {
        "question": "Which is the first Indian sound film?",
        "options": [
          "Raja Harishchandra",
          "Alam Ara",
          "Mughal-E-Azam",
          "Mother India",
        ],
        "answer": "Alam Ara",
      },
      {
        "question": "Who directed the movie 'Inception'?",
        "options": ["Spielberg", "Cameron", "Nolan", "Tarantino"],
        "answer": "Nolan",
      },
      {
        "question": "Which superhero is known as 'The Dark Knight'?",
        "options": ["Superman", "Batman", "Ironman", "Spiderman"],
        "answer": "Batman",
      },
      {
        "question": "Which streaming platform released 'Money Heist'?",
        "options": ["Prime", "Netflix", "Hotstar", "HBO"],
        "answer": "Netflix",
      },
      {
        "question": "Who played Iron Man?",
        "options": [
          "Chris Evans",
          "Chris Hemsworth",
          "Robert Downey Jr.",
          "Tom Holland",
        ],
        "answer": "Robert Downey Jr.",
      },
      {
        "question": "What is the highest-grossing film of all time?",
        "options": ["Titanic", "Avatar", "Avengers: Endgame", "Avatar 2"],
        "answer": "Avatar",
      },
      {
        "question": "Which actor is famous for saying 'I'll be back'?",
        "options": [
          "Sylvester Stallone",
          "Bruce Willis",
          "Arnold Schwarzenegger",
          "Tom Cruise",
        ],
        "answer": "Arnold Schwarzenegger",
      },
    ],

    // ✅ Advanced Java
    "Advanced Java": [
      {
        "question": "Which of these is not a Java feature?",
        "options": ["Object-Oriented", "Portable", "Use of pointers", "Robust"],
        "answer": "Use of pointers",
      },
      {
        "question": "Which keyword is used for inheritance?",
        "options": ["super", "this", "extends", "implements"],
        "answer": "extends",
      },
      {
        "question": "Which collection class allows key-value pairs?",
        "options": ["List", "Set", "Map", "Array"],
        "answer": "Map",
      },
      {
        "question": "What does JVM stand for?",
        "options": [
          "Java Virtual Machine",
          "Java Verified Machine",
          "Just Virtual Mode",
          "None",
        ],
        "answer": "Java Virtual Machine",
      },
      {
        "question": "Which exception is unchecked?",
        "options": [
          "IOException",
          "SQLException",
          "RuntimeException",
          "FileNotFoundException",
        ],
        "answer": "RuntimeException",
      },
      {
        "question": "Which package contains the Collection Framework?",
        "options": ["java.io", "java.lang", "java.util", "java.sql"],
        "answer": "java.util",
      },
      {
        "question": "What is used to handle multiple threads?",
        "options": [
          "Synchronization",
          "Serialization",
          "Abstraction",
          "Encapsulation",
        ],
        "answer": "Synchronization",
      },
      {
        "question": "What is the default value of a boolean variable?",
        "options": ["True", "False", "0", "null"],
        "answer": "False",
      },
      {
        "question": "Which keyword is used to prevent inheritance?",
        "options": ["static", "const", "final", "protected"],
        "answer": "final",
      },
      {
        "question": "Which class is the parent of all classes in Java?",
        "options": ["Object", "Main", "Class", "System"],
        "answer": "Object",
      },
    ],
  };

  @override
  void initState() {
    super.initState();

    final title = widget.quizData["title"]?.trim() ?? "";
    questions = quizBank[title] ?? [];

    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _setSlideAnimation(fromRight: true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.forward());
    startTimer();
  }

  void _setSlideAnimation({required bool fromRight}) {
    _slideAnimation = Tween<Offset>(
      begin: Offset(fromRight ? 1.0 : -1.0, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (timeLeft > 0) {
        setState(() => timeLeft--);
      } else {
        t.cancel();
        _submitQuiz(autoSubmit: true);
      }
    });
  }

  void _selectAnswer(String selected) {
    setState(() => selectedAnswers[currentIndex] = selected);
  }

  void _nextQuestion() {
    if (currentIndex < questions.length - 1) {
      _nextFromRight = true;
      _animateTo(currentIndex + 1);
    } else {
      _showSubmitDialog();
    }
  }

  void _previousQuestion() {
    if (currentIndex > 0) {
      _nextFromRight = false;
      _animateTo(currentIndex - 1);
    }
  }

  void _animateTo(int newIndex) {
    _controller.reset();
    _setSlideAnimation(fromRight: _nextFromRight);
    setState(() => currentIndex = newIndex);
    _controller.forward();
  }

  Future<void> _showSubmitDialog() async {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF1E1E2C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.assignment_turned_in,
                  color: Colors.amberAccent,
                  size: 60,
                ),
                const SizedBox(height: 15),
                const Text(
                  "Submit Quiz?",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Are you sure you want to submit your answers?",
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade700,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        "Cancel",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.greenAccent.shade700,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _submitQuiz();
                      },
                      child: const Text("Submit"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<bool> _showExitDialog() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF1E1E2C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.redAccent,
                  size: 60,
                ),
                const SizedBox(height: 15),
                const Text(
                  "Exit Quiz?",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Are you sure you want to exit the quiz? Your progress will be lost.",
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade700,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text("No"),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text("Yes"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    return shouldExit ?? false;
  }

  void _submitQuiz({bool autoSubmit = false}) async {
    timer?.cancel();
    score = 0;
    List<Map<String, dynamic>> answered = [];

    for (int i = 0; i < questions.length; i++) {
      final correct = questions[i]['answer'].toString().trim();
      final selected = selectedAnswers[i]?.trim() ?? "";
      if (correct.toLowerCase() == selected.toLowerCase()) score++;

      answered.add({
        "question": questions[i]['question'],
        "correctAnswer": correct,
        "selectedAnswer": selected.isEmpty ? "No Answer" : selected,
      });
    }

    await UserStore.saveCompletedQuiz({
      'title': widget.quizData['title'],
      'score': '$score/${questions.length}',
      'date': DateFormat('MMM d').format(DateTime.now()),
    });

    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      '/result',
      arguments: {
        'correct': score,
        'total': questions.length,
        'answeredQuestions': answered,
      },
    );
  }

  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secs";
  }

  Color _getProgressColor(double progress) {
    if (progress < 0.4) return Colors.greenAccent;
    if (progress < 0.8) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  @override
  void dispose() {
    timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.quizData["title"] ?? "Quiz")),
        body: const Center(child: Text("No questions available.")),
      );
    }

    final question = questions[currentIndex];
    final selected = selectedAnswers[currentIndex];
    final progress = (currentIndex + 1) / questions.length;

    return WillPopScope(
      onWillPop: () async {
        final exit = await _showExitDialog();
        if (exit && mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0F2027),
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(90),
          child: AppBar(
            backgroundColor: const Color(0xFF1B1B2F),
            title: Text(widget.quizData["title"] ?? "Quiz"),
            centerTitle: true,
            flexibleSpace: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // 🕒 Timer
                Padding(
                  padding: const EdgeInsets.only(right: 15, bottom: 5),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 1.0, end: timeLeft / 120),
                      duration: const Duration(seconds: 1),
                      builder: (context, value, child) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 38,
                              height: 38,
                              child: CircularProgressIndicator(
                                value: value,
                                strokeWidth: 4,
                                backgroundColor: Colors.white24,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  timeLeft > 30
                                      ? Colors.greenAccent
                                      : (timeLeft > 10
                                            ? Colors.orangeAccent
                                            : Colors.redAccent),
                                ),
                              ),
                            ),
                            Text(
                              _formatTime(timeLeft),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                // 📊 Animated Progress Bar with color change
                Padding(
                  padding: const EdgeInsets.only(
                    left: 20,
                    right: 20,
                    bottom: 8,
                  ),
                  child: Column(
                    children: [
                      TweenAnimationBuilder<Color?>(
                        tween: ColorTween(
                          begin: Colors.greenAccent,
                          end: _getProgressColor(progress),
                        ),
                        duration: const Duration(milliseconds: 500),
                        builder: (context, color, _) {
                          return LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: Colors.white24,
                            color: color,
                            borderRadius: BorderRadius.circular(10),
                          );
                        },
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${currentIndex + 1} / ${questions.length} questions completed",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // 🧠 Question Body
        body: Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
            ),
          ),
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF141E30), Color(0xFF243B55)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Text(
                    "Q${currentIndex + 1}: ${question['question']}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Option Cards
                Expanded(
                  child: ListView(
                    children: question['options'].map<Widget>((opt) {
                      final isSelected = selected == opt;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.greenAccent.shade700
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected
                                  ? Colors.greenAccent.withOpacity(0.6)
                                  : Colors.black26,
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => _selectAnswer(opt),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 16,
                                horizontal: 12,
                              ),
                              child: Text(
                                opt,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 12),

                // Navigation Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed: currentIndex > 0 ? _previousQuestion : null,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text("Previous"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orangeAccent,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 18,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _nextQuestion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            currentIndex < questions.length - 1
                                ? "Next"
                                : "Finish",
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            currentIndex < questions.length - 1
                                ? Icons.arrow_forward
                                : Icons.check,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
