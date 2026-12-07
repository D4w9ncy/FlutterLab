import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Допоміжні функції для роботи з датами у форматі застосунку (ЛР6)
class TaskDateHelper {
  TaskDateHelper._();

  static const List<String> _monthsUk = [
    'січня',
    'лютого',
    'березня',
    'квітня',
    'травня',
    'червня',
    'липня',
    'серпня',
    'вересня',
    'жовтня',
    'листопада',
    'грудня',
  ];

  /// Форматує DateTime у рядок вигляду "10 жовтня 2026"
  static String formatDate(DateTime date) {
    return '${date.day} ${_monthsUk[date.month - 1]} ${date.year}';
  }

  /// Форматує DateTime у рядок часу вигляду "18:00"
  static String formatTime(DateTime date) {
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Парсить українську дату ("10 жовтня 2026") та час ("18:00") у DateTime
  static DateTime? tryParse(String dateStr, String timeStr) {
    try {
      final dateParts = dateStr.trim().split(RegExp(r'\s+'));
      if (dateParts.length < 3) return null;
      final day = int.tryParse(dateParts[0]);
      final monthIndex = _monthsUk.indexOf(dateParts[1].toLowerCase());
      final year = int.tryParse(dateParts[2]);
      if (day == null || monthIndex == -1 || year == null) return null;

      final timeParts = timeStr.trim().split(':');
      final hour = timeParts.isNotEmpty ? (int.tryParse(timeParts[0]) ?? 18) : 18;
      final minute = timeParts.length > 1 ? (int.tryParse(timeParts[1]) ?? 0) : 0;

      return DateTime(year, monthIndex + 1, day, hour, minute);
    } catch (_) {
      return null;
    }
  }

  static DateTime? parseTimestampOrString(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}

/// Статус виконання завдання
enum TaskStatus {
  new_('Нове', Icons.add_box_outlined, AppColors.neutral, AppColors.neutralContainer),
  inProgress('В процесі', Icons.access_time, AppColors.warning, AppColors.warningContainer),
  completed('Виконано', Icons.check, AppColors.success, AppColors.successContainer),
  overdue('Прострочено', Icons.warning_amber_rounded, AppColors.danger, AppColors.dangerContainer);

  final String label;
  final IconData icon;
  final Color color;
  final Color containerColor;

  const TaskStatus(this.label, this.icon, this.color, this.containerColor);
}

/// Варіант сортування завдань
enum TaskSortOption {
  deadline('За строком'),
  title('За назвою'),
  status('За статусом');

  final String label;
  const TaskSortOption(this.label);
}

/// Модель завдання
class TaskItem {
  final String id;
  final String title;
  final String description;
  final String category;
  final String dueDate;
  final String dueTime;
  final TaskStatus status;
  final bool isCompleted;
  final DateTime? dueAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const TaskItem({
    required this.id,
    required this.title,
    this.description = '',
    required this.category,
    required this.dueDate,
    required this.dueTime,
    required this.status,
    this.isCompleted = false,
    this.dueAt,
    this.createdAt,
    this.updatedAt,
  });

  String get formattedDeadline => '$dueDate · $dueTime';

  DateTime? get effectiveDueAt => dueAt ?? TaskDateHelper.tryParse(dueDate, dueTime);

  /// Автоматично обчислює статус "Прострочено" згідно з ЛР2 FR-12
  TaskStatus get computedStatus {
    if (isCompleted || status == TaskStatus.completed) {
      return TaskStatus.completed;
    }
    final deadline = effectiveDueAt;
    if (deadline != null && deadline.isBefore(DateTime.now())) {
      return TaskStatus.overdue;
    }
    if (status == TaskStatus.overdue) {
      return TaskStatus.new_;
    }
    return status;
  }

  TaskItem withComputedStatus() {
    final nextStatus = computedStatus;
    if (nextStatus == status) return this;
    return copyWith(status: nextStatus);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'dueDate': dueDate,
      'dueTime': dueTime,
      'status': status.name,
      'isCompleted': isCompleted,
      if (dueAt != null) 'dueAt': dueAt!.toIso8601String(),
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'dueDate': dueDate,
      'dueTime': dueTime,
      'status': status.name,
      'isCompleted': isCompleted,
      'dueAt': effectiveDueAt != null ? Timestamp.fromDate(effectiveDueAt!) : null,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    TaskStatus taskStatus;
    try {
      taskStatus = TaskStatus.values.firstWhere((s) => s.name == json['status']);
    } catch (_) {
      taskStatus = TaskStatus.new_;
    }

    return TaskItem(
      id: json['id'] as String? ?? 'task-${DateTime.now().millisecondsSinceEpoch}',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'Домашні справи',
      dueDate: json['dueDate'] as String? ?? '10 жовтня 2026',
      dueTime: json['dueTime'] as String? ?? '18:00',
      status: taskStatus,
      isCompleted: json['isCompleted'] as bool? ?? false,
      dueAt: TaskDateHelper.parseTimestampOrString(json['dueAt']),
      createdAt: TaskDateHelper.parseTimestampOrString(json['createdAt']),
      updatedAt: TaskDateHelper.parseTimestampOrString(json['updatedAt']),
    );
  }

  factory TaskItem.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return TaskItem.fromJson({
      ...data,
      'id': doc.id,
    });
  }

  TaskItem copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? dueDate,
    String? dueTime,
    TaskStatus? status,
    bool? isCompleted,
    DateTime? dueAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      dueDate: dueDate ?? this.dueDate,
      dueTime: dueTime ?? this.dueTime,
      status: status ?? this.status,
      isCompleted: isCompleted ?? this.isCompleted,
      dueAt: dueAt ?? this.dueAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Модель категорії
class CategoryItem {
  final String id;
  final String name;
  final int taskCount;
  final int completedCount;
  final IconData icon;
  final DateTime? createdAt;

  const CategoryItem({
    required this.id,
    required this.name,
    required this.taskCount,
    this.completedCount = 0,
    required this.icon,
    this.createdAt,
  });

  double get progress => taskCount > 0 ? (completedCount / taskCount).clamp(0.0, 1.0) : 0.0;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'taskCount': taskCount,
      'completedCount': completedCount,
      'iconCodePoint': icon.codePoint,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'name': name,
      'taskCount': taskCount,
      'completedCount': completedCount,
      'iconCodePoint': icon.codePoint,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    final codePoint = json['iconCodePoint'] as int?;
    IconData iconData = Icons.folder_outlined;
    if (codePoint != null) {
      if (codePoint == Icons.restaurant.codePoint) {
        iconData = Icons.restaurant;
      } else if (codePoint == Icons.cleaning_services_outlined.codePoint) {
        iconData = Icons.cleaning_services_outlined;
      } else if (codePoint == Icons.shopping_bag_outlined.codePoint) {
        iconData = Icons.shopping_bag_outlined;
      } else if (codePoint == Icons.build_outlined.codePoint) {
        iconData = Icons.build_outlined;
      }
    }
    return CategoryItem(
      id: json['id'] as String? ?? 'cat-${DateTime.now().millisecondsSinceEpoch}',
      name: json['name'] as String? ?? '',
      taskCount: json['taskCount'] as int? ?? 0,
      completedCount: json['completedCount'] as int? ?? 0,
      icon: iconData,
      createdAt: TaskDateHelper.parseTimestampOrString(json['createdAt']),
    );
  }

  factory CategoryItem.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return CategoryItem.fromJson({
      ...data,
      'id': doc.id,
    });
  }

  CategoryItem copyWith({
    String? id,
    String? name,
    int? taskCount,
    int? completedCount,
    IconData? icon,
    DateTime? createdAt,
  }) {
    return CategoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      taskCount: taskCount ?? this.taskCount,
      completedCount: completedCount ?? this.completedCount,
      icon: icon ?? this.icon,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Статичні mock-дані та простий in-memory стан для завдань
class MockData {
  MockData._();

  static const String appName = 'Органайзер домашніх справ';
  static const String userName = 'Артем';
  static const String userEmail = 'user@пошта.укр';
  static const String userInitials = 'А';

  // Статистика на Головній сторінці (динамічно враховує новостворені справи)
  static int get statNew => 5 + _tasks.where((t) => t.id.startsWith('task-user-')).length;
  static const int statInProgress = 2;
  static const int statCompleted = 12;
  static const int statOverdue = 1;

  // Категорії
  static const List<CategoryItem> categories = [
    CategoryItem(
      id: 'cat-kitchen',
      name: 'Кухня',
      taskCount: 4,
      completedCount: 2,
      icon: Icons.restaurant,
    ),
    CategoryItem(
      id: 'cat-cleaning',
      name: 'Прибирання',
      taskCount: 3,
      completedCount: 1,
      icon: Icons.cleaning_services_outlined,
    ),
    CategoryItem(
      id: 'cat-shopping',
      name: 'Покупки',
      taskCount: 2,
      completedCount: 1,
      icon: Icons.shopping_bag_outlined,
    ),
    CategoryItem(
      id: 'cat-repair',
      name: 'Ремонт',
      taskCount: 0,
      completedCount: 0,
      icon: Icons.build_outlined,
    ),
  ];

  // Основний список завдань (динамічний для підтримки додавання)
  static final List<TaskItem> _tasks = [
    const TaskItem(
      id: 'task-1',
      title: 'Протерти пил на полицях',
      description: 'Протерти пил на полицях у вітальні та спальні спеціальною серветкою з мікрофібри.',
      category: 'Прибирання',
      dueDate: '9 жовтня 2026',
      dueTime: '18:00',
      status: TaskStatus.overdue,
      isCompleted: false,
    ),
    const TaskItem(
      id: 'task-2',
      title: 'Винести сміття',
      description: 'Зібрати сміття з кухні та санвузла, винести в контейнери для сортування.',
      category: 'Прибирання',
      dueDate: '10 жовтня 2026',
      dueTime: '09:00',
      status: TaskStatus.completed,
      isCompleted: true,
    ),
    const TaskItem(
      id: 'task-3',
      title: 'Помити посуд',
      description: 'Помити тарілки, чашки та каструлю після обіду. Витерти чистий посуд і розкласти його по місцях. Наприкінці сполоснути раковину та протерти стільницю біля неї.',
      category: 'Кухня',
      dueDate: '10 жовтня 2026',
      dueTime: '14:30',
      status: TaskStatus.inProgress,
      isCompleted: false,
    ),
    const TaskItem(
      id: 'task-4',
      title: 'Купити молоко',
      description: 'Купити пастеризоване молоко 2.5% та хліб.',
      category: 'Покупки',
      dueDate: '10 жовтня 2026',
      dueTime: '16:00',
      status: TaskStatus.new_,
      isCompleted: false,
    ),
    const TaskItem(
      id: 'task-5',
      title: 'Помити підлогу в коридорі',
      description: 'Підмести та помити підлогу у передпокої та коридорі.',
      category: 'Прибирання',
      dueDate: '11 жовтня 2026',
      dueTime: '10:00',
      status: TaskStatus.new_,
      isCompleted: false,
    ),
    const TaskItem(
      id: 'task-6',
      title: 'Купити засіб для миття посуду',
      description: 'Взяти екологічний миючий засіб без різкого запаху.',
      category: 'Покупки',
      dueDate: '11 жовтня 2026',
      dueTime: '12:00',
      status: TaskStatus.new_,
      isCompleted: false,
    ),
  ];

  static List<TaskItem> get tasks => List.unmodifiable(_tasks);

  /// Додавання нового завдання в початок списку
  static void addTask(TaskItem task) {
    _tasks.insert(0, task);
  }

  /// Оновлення існуючого завдання
  static void updateTask(TaskItem task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
    }
  }

  /// Видалення завдання
  static void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
  }

  // Завдання на сьогодні для Головної
  static List<TaskItem> get todayTasks {
    final today = _tasks.where((t) => t.dueDate.contains('10 жовтня')).toList();
    if (today.isNotEmpty) return today;
    return _tasks.take(4).toList();
  }

  // Одне прострочене завдання для блоку праворуч
  static TaskItem get overdueTask => _tasks.firstWhere(
        (t) => t.status == TaskStatus.overdue,
        orElse: () => _tasks.first,
      );
}
