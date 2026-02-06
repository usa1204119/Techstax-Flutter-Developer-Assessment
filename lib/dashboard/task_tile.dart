import 'package:flutter/material.dart';
import 'task_model.dart';
import '../app/theme.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleComplete;
  final VoidCallback? onEdit;

  const TaskTile({
    super.key,
    required this.task,
    this.onDelete,
    this.onToggleComplete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    
    return Card(
      margin: EdgeInsets.only(bottom: isMobile ? 12 : 8),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppTheme.getResponsivePadding(context) * 0.75,
          vertical: isMobile ? 8 : 4,
        ),
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: onToggleComplete != null 
              ? (value) => onToggleComplete!() 
              : null,
          activeColor: AppTheme.primaryYellow,
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontSize: AppTheme.getResponsiveFontSize(context, 14, tabletSize: 15, desktopSize: 16),
            decoration: task.isCompleted 
                ? TextDecoration.lineThrough 
                : TextDecoration.none,
            color: task.isCompleted 
                ? (Theme.of(context).brightness == Brightness.dark ? AppTheme.textSecondary : Colors.grey[600])
                : (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87),
          ),
          maxLines: isMobile ? 2 : 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onEdit != null)
              IconButton(
                icon: Icon(
                  Icons.edit,
                  color: AppTheme.primaryYellow,
                  size: AppTheme.getResponsiveFontSize(context, 20, tabletSize: 22, desktopSize: 24),
                ),
                onPressed: onEdit,
              ),
            if (onDelete != null)
              IconButton(
                icon: Icon(
                  Icons.delete,
                  color: Colors.redAccent,
                  size: AppTheme.getResponsiveFontSize(context, 20, tabletSize: 22, desktopSize: 24),
                ),
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}
