import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'score_page.dart';

class QuestionsPage extends StatefulWidget {
  final String categoryId;
  final String levelId;
  final int currentLevel;
  final int totalLevels;

  QuestionsPage({
    required this.categoryId,
    required this.levelId,
    required this.currentLevel,
    required this.totalLevels,
  });

  @override
  _QuestionsPageState createState() => _QuestionsPageState();
}

class _QuestionsPageState extends State<QuestionsPage> {
  int _score = 0;
  int _currentQuestionIndex = 0;
  List<DocumentSnapshot> _questions = [];
  String? _selectedOption;
  bool _isOptionSelected = false;
  bool _isCorrect = false;
  bool _showProgressIndicator = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  void _loadQuestions() async {
    final CollectionReference questions = FirebaseFirestore.instance
        .collection('categories')
        .doc(widget.categoryId)
        .collection('levels')
        .doc(widget.levelId)
        .collection('questions');

    final snapshot = await questions.get();
    setState(() {
      _questions = snapshot.docs;
    });
  }

  void _handleOptionTap(String selectedOption) {
    if (_questions.isEmpty) return;

    final correctOption = _questions[_currentQuestionIndex]['correctOption'];

    setState(() {
      _selectedOption = selectedOption;
      _isOptionSelected = true;
      _isCorrect = selectedOption == correctOption;
      if (_isCorrect) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      if (_currentQuestionIndex < _questions.length - 1) {
        _currentQuestionIndex++;
        _selectedOption = null;
        _isOptionSelected = false;
      } else {
        _showProgress();
      }
    });
  }

  void _skipQuestion() {
    _nextQuestion();
  }

  void _showProgress() {
    setState(() {
      _showProgressIndicator = true;
    });
    Future.delayed(Duration(seconds: 2), () {
      setState(() {
        _showProgressIndicator = false;
        _completeLevel();
      });
    });
  }

  void _completeLevel() {
    if (widget.currentLevel == widget.totalLevels) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ScorePage(score: _score),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => QuestionsPage(
            categoryId: widget.categoryId,
            levelId: 'level${widget.currentLevel + 1}',
            currentLevel: widget.currentLevel + 1,
            totalLevels: widget.totalLevels,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Level ${widget.currentLevel}')),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: widget.currentLevel / widget.totalLevels,
          ),
          Expanded(
            child: _questions.isEmpty
                ? Center(child: CircularProgressIndicator())
                : _showProgressIndicator
                ? Center(child: CircularProgressIndicator())
                : _buildQuestionCard(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard() {
    final question = _questions[_currentQuestionIndex];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(color: Colors.lightGreen,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20,),
                  Container(
                    height: 170,


                    decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(15)

                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 30,left: 20,right: 20),
                      child: Text(
                        question['question'],
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  ...question['options'].map<Widget>((option) {
                    return Container(

                      margin: EdgeInsets.all(3),

                      child: ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),

                        title: Text(option),
                        tileColor: _isOptionSelected && _selectedOption == option
                            ? (_isCorrect ? Colors.green : Colors.red)
                            : Colors.grey,
                        onTap: _isOptionSelected ? null : () => _handleOptionTap(option),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton(
                onPressed: _isOptionSelected ? _nextQuestion : null,
                child: Text('Next'),
              ),
              ElevatedButton(
                onPressed: _skipQuestion,
                child: Text('Skip'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}