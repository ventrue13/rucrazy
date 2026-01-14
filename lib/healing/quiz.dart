import 'package:flutter/material.dart';

enum QuizType { mentalFatigue, fishAdaptability }

// 题目数据模型
class QuizQuestion {
  final String title;
  QuizQuestion({required this.title});
}

class TestingQuizPage extends StatefulWidget {
  final QuizType quizType;
  const TestingQuizPage({super.key, required this.quizType});

  @override
  State<TestingQuizPage> createState() => _TestingQuizPageState();
}

class _TestingQuizPageState extends State<TestingQuizPage> {
  // 模拟题目数据
  final List<QuizQuestion> _questions = [
    QuizQuestion(title: "“老板经过时，你切换窗口的自然程度？”"),
    QuizQuestion(title: "“周五下午三点后，你产生‘逃离地球’念头的频率？”"),
    QuizQuestion(title: "“看到同事在群里发‘收到’，你内心翻白眼的程度？”"),
  ];

  int _currentIndex = 0; // 当前题号
  int _selectedStars = 0; // 当前选中的星级 (0-5)
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // 切换下一题的逻辑
  void _nextQuestion() {
    if (_selectedStars == 0) {
      // 如果没作答，可以加个简单的提示
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("请先打分再继续哦~"),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedStars = 0; // 重置下一题的星级
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // 全部答完
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9EC),
      body: SafeArea(
        child: Column(
          children: [
            // 顶部导航栏
            _buildAppBar(),

            // 进度和题号
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Row(
                children: [
                  _buildIndexTag(),
                  const SizedBox(width: 15),
                  Expanded(child: _buildProgressBar()),
                ],
              ),
            ),

            // 题目内容区域 (PageView)
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(), // 禁止手动滑动
                itemCount: _questions.length,
                itemBuilder: (context, index) {
                  return _buildQuestionContent(_questions[index]);
                },
              ),
            ),

            // 下一题按钮
            _buildNextButton(),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, size: 35),
            onPressed: () => Navigator.pop(context),
          ),
          const Text(
            "疯值测评 📊",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndexTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E5F5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "题目 ${_currentIndex + 1} / ${_questions.length}",
        style: const TextStyle(
          color: Colors.purple,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LinearProgressIndicator(
        value: (_currentIndex + 1) / _questions.length,
        minHeight: 8,
        backgroundColor: Colors.grey.shade200,
        color: Colors.purple,
      ),
    );
  }

  Widget _buildQuestionContent(QuizQuestion question) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            question.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 60),
          // 五角星打分
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return GestureDetector(
                onTap: () => setState(() => _selectedStars = index + 1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(
                    _selectedStars > index ? Icons.star : Icons.star_border,
                    size: 50,
                    color: _selectedStars > index
                        ? Colors.orange
                        : Colors.grey.shade300,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "完全没有",
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "程度拉满",
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNextButton() {
    return GestureDetector(
      onTap: _nextQuestion,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 40),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(width: 2.5, color: Colors.black),
          boxShadow: const [
            BoxShadow(offset: Offset(4, 4), color: Colors.black),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          _currentIndex == _questions.length - 1 ? "完成测评" : "下一题",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }
}
