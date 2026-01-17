import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';

enum QuizType { mentalFatigue, fishAdaptability }

/// 对应数据库 quiz_definitions 结构，解析整套题目的 content_json
class QuizSet {
  final int id;
  final String title;
  final List<dynamic> questions; // 解析自 content_json 中的题目列表

  QuizSet({required this.id, required this.title, required this.questions});

  factory QuizSet.fromMap(Map<String, dynamic> map) {
    // 假设 content_json 的格式为 {"questions": [{"text": "...", "id": 1}, ...]}
    final jsonContent = map['content_json'] as Map<String, dynamic>?;
    return QuizSet(
      id: map['id'],
      title: map['title'],
      questions: jsonContent?['questions'] ?? [],
    );
  }
}

class QuizPage extends StatefulWidget {
  final QuizType quizType;
  const QuizPage({super.key, required this.quizType});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final _supabase = Supabase.instance.client;
  QuizSet? _quizSet;
  bool _isLoading = true;

  int _currentIndex = 0;
  int _selectedStars = 0;
  int _totalScore = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fetchRandomQuizSet();
  }

  /// 逻辑修正：从数据库随机获取一套题目记录
  Future<void> _fetchRandomQuizSet() async {
    try {
      // 获取所有激活的测评套题
      final response = await _supabase
          .from('quiz_definitions')
          .select()
          .eq('is_active', true);

      final List data = response as List;

      if (data.isNotEmpty) {
        // 随机选择一套题目
        final randomIndex = Random().nextInt(data.length);
        setState(() {
          _quizSet = QuizSet.fromMap(data[randomIndex]);
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("获取测评套题失败: $e");
      setState(() => _isLoading = false);
    }
  }

  /// 测评结束：计算分数并写入 user_quiz_logs
  Future<void> _finishQuiz() async {
    if (_quizSet == null) return;

    final userId = _supabase.auth.currentUser?.id;

    // 计算最终分数：基于该套题目的总数映射到 60-100 分
    double ratio = _totalScore / (_quizSet!.questions.length * 5);
    int finalCrazyScore = 60 + (ratio * 40).toInt();
    finalCrazyScore = finalCrazyScore.clamp(60, 100);

    try {
      await _supabase.from('user_quiz_logs').insert({
        'user_id': userId,
        'quiz_id': _quizSet!.id,
        'score': finalCrazyScore,
        'analysis_result': _getAnalysisText(finalCrazyScore),
      });
    } catch (e) {
      debugPrint("保存测评结果失败: $e");
    }

    if (mounted) {
      Navigator.pop(context, finalCrazyScore);
    }
  }

  String _getAnalysisText(int score) {
    if (score > 90) return "精神状态极度不稳定";
    if (score > 75) return "表面没疯内心已炸";
    return "尚在人类理解范围内";
  }

  void _nextQuestion() {
    if (_selectedStars == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("请先打分再继续哦~"),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    _totalScore += _selectedStars;

    if (_currentIndex < _quizSet!.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedStars = 0;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishQuiz();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9EC),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.purple),
              )
            : (_quizSet == null || _quizSet!.questions.isEmpty)
            ? const Center(child: Text("暂无可用题目，请稍后再试"))
            : Column(
                children: [
                  _buildAppBar(_quizSet!.title),
                  _buildProgressSection(),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _quizSet!.questions.length,
                      itemBuilder: (context, index) {
                        final questionData = _quizSet!.questions[index];
                        return _buildQuestionContent(
                          questionData['text'] ?? "题目加载出错",
                        );
                      },
                    ),
                  ),
                  _buildNextButton(),
                  const SizedBox(height: 50),
                ],
              ),
      ),
    );
  }

  // --- UI 组件保持原有风格，适配动态题目数量 ---

  Widget _buildAppBar(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, size: 35),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF3E5F5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "题目 ${_currentIndex + 1} / ${_quizSet!.questions.length}",
              style: const TextStyle(
                color: Colors.purple,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / _quizSet!.questions.length,
                minHeight: 8,
                backgroundColor: Colors.grey.shade200,
                color: Colors.purple,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionContent(String questionText) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            questionText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 60),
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
          _currentIndex == _quizSet!.questions.length - 1 ? "完成测评" : "下一题",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }
}
