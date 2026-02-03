import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../models/history_record.dart';
import '../services/api_service.dart';
import '../widgets/menu_input_section.dart';
import '../widgets/decide_button.dart';
import '../widgets/slot_machine_animation.dart';
import '../widgets/result_display.dart';
import '../widgets/history_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService _apiService = ApiService();

  List<MenuItem> _menus = [];
  List<HistoryRecord> _history = [];

  bool _isLoadingMenus = true;
  bool _isLoadingHistory = true;
  bool _isDeciding = false;

  // Decision state
  String? _selectedResult;
  bool _showSlotAnimation = false;
  bool _showResultAnimation = false;
  List<String> _animationItems = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([
      _loadMenus(),
      _loadHistory(),
    ]);
  }

  Future<void> _loadMenus() async {
    try {
      setState(() => _isLoadingMenus = true);
      final menus = await _apiService.getMenus();
      setState(() {
        _menus = menus;
        _isLoadingMenus = false;
      });
    } catch (e) {
      setState(() => _isLoadingMenus = false);
      _showError('加载菜单失败: $e');
    }
  }

  Future<void> _loadHistory() async {
    try {
      setState(() => _isLoadingHistory = true);
      final history = await _apiService.getHistory(days: 5);
      setState(() {
        _history = history;
        _isLoadingHistory = false;
      });
    } catch (e) {
      setState(() => _isLoadingHistory = false);
      _showError('加载历史记录失败: $e');
    }
  }

  Future<void> _addMenu(String name) async {
    try {
      await _apiService.addMenu(name);
      await _loadMenus();
    } catch (e) {
      _showError('添加菜单失败: $e');
    }
  }

  Future<void> _deleteMenu(String id) async {
    try {
      await _apiService.deleteMenu(id);
      await _loadMenus();
    } catch (e) {
      _showError('删除菜单失败: $e');
    }
  }

  Future<void> _decide() async {
    if (_menus.isEmpty) {
      _showError('请先添加一些菜单选项');
      return;
    }

    setState(() {
      _isDeciding = true;
      _showSlotAnimation = true;
      _showResultAnimation = false;
      _selectedResult = null;
      _animationItems = _menus.map((m) => m.name).toList();
    });

    try {
      // Call API to get the decision
      final response = await _apiService.decide();

      // Wait a bit then set the result (the slot animation will pick this up)
      setState(() {
        _selectedResult = response.selectedMenu.name;
      });
    } catch (e) {
      setState(() {
        _isDeciding = false;
        _showSlotAnimation = false;
      });
      _showError('决策失败: $e');
    }
  }

  void _onSlotAnimationComplete() {
    setState(() {
      _showSlotAnimation = false;
      _showResultAnimation = true;
      _isDeciding = false;
    });

    // Reload history to show the new record
    _loadHistory();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade400,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🍜 '),
            Text('午餐救星'),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsetsDirectional.all(16),
          child: Column(
            children: [
              // Menu Input Section
              MenuInputSection(
                menus: _menus,
                onAddMenu: _addMenu,
                onDeleteMenu: _deleteMenu,
              ),

              const SizedBox(height: 24),

              // Decision Area
              Container(
                width: double.infinity,
                padding: const EdgeInsetsDirectional.symmetric(vertical: 40),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.orange.shade50,
                      Colors.amber.shade50,
                    ],
                    begin: AlignmentDirectional.topCenter,
                    end: AlignmentDirectional.bottomCenter,
                  ),
                  borderRadius: BorderRadiusDirectional.circular(20),
                ),
                child: Column(
                  children: [
                    // Decide Button
                    DecideButton(
                      enabled: _menus.isNotEmpty && !_isLoadingMenus,
                      isDeciding: _isDeciding,
                      onPressed: _decide,
                    ),

                    const SizedBox(height: 32),

                    // Animation / Result Display Area
                    SizedBox(
                      height: 180,
                      child: Center(
                        child: _buildResultArea(),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // History Section
              HistorySection(
                history: _history,
                isLoading: _isLoadingHistory,
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultArea() {
    if (_showSlotAnimation && _animationItems.isNotEmpty) {
      return SlotMachineAnimation(
        items: _animationItems,
        finalResult: _selectedResult ?? _animationItems.first,
        onComplete: _onSlotAnimationComplete,
      );
    }

    if (_showResultAnimation && _selectedResult != null) {
      return ResultDisplay(
        result: _selectedResult!,
        showAnimation: true,
      );
    }

    // Default empty state
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.touch_app,
          size: 48,
          color: Colors.grey.shade400,
        ),
        const SizedBox(height: 12),
        Text(
          '点击上方按钮开始决策',
          style: TextStyle(
            color: Colors.grey.shade500,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
