import 'package:flutter/material.dart';
import '../models/menu_item.dart';

class MenuInputSection extends StatefulWidget {
  final List<MenuItem> menus;
  final Function(String) onAddMenu;
  final Function(String) onDeleteMenu;

  const MenuInputSection({
    super.key,
    required this.menus,
    required this.onAddMenu,
    required this.onDeleteMenu,
  });

  @override
  State<MenuInputSection> createState() => _MenuInputSectionState();
}

class _MenuInputSectionState extends State<MenuInputSection> {
  final TextEditingController _controller = TextEditingController();
  bool _isAdding = false;

  Future<void> _handleAdd() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;

    setState(() => _isAdding = true);
    try {
      await widget.onAddMenu(name);
      _controller.clear();
    } finally {
      if (mounted) {
        setState(() => _isAdding = false);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadiusDirectional.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '菜单列表',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade800,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: '输入餐厅/菜品名称',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onSubmitted: (_) => _handleAdd(),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _isAdding ? null : _handleAdd,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusDirectional.circular(12),
                  ),
                ),
                child: _isAdding
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('添加'),
              ),
            ],
          ),
          if (widget.menus.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.menus.map((menu) {
                return Chip(
                  label: Text(menu.name),
                  deleteIcon: const Icon(Icons.close, size: 18),
                  onDeleted: () => widget.onDeleteMenu(menu.id),
                  backgroundColor: Colors.orange.shade50,
                  labelStyle: TextStyle(color: Colors.orange.shade800),
                  deleteIconColor: Colors.orange.shade600,
                );
              }).toList(),
            ),
          ],
          if (widget.menus.isEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 16),
              child: Center(
                child: Text(
                  '还没有添加任何菜单，快来添加吧！',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
