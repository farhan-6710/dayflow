import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/dummy_data/dummy_projects.dart';
import 'package:dayflow/constants/dummy_data/dummy_tasks.dart';
import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/models/status_filter.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';

void main() {
  test('StatusFilter.matches keeps only the chosen status', () {
    expect(StatusFilter.all.matches(isActive: false), isTrue);
    expect(StatusFilter.active.matches(isActive: false), isFalse);
    expect(StatusFilter.inactive.matches(isActive: false), isTrue);
    expect(StatusFilter.inactive.matches(isActive: true), isFalse);
  });

  group('ListStore', () {
    final day = DateTime(2026, 12, 9);
    final extra = Project(
      id: 'x',
      name: 'Extra',
      clientId: null,
      color: const Color(0xFF000000),
      createdAt: day,
      updatedAt: day,
    );

    test('adds, updates, removes and moves without changing old lists', () {
      final store = ListStore<Project>(DummyProjects.all);
      final before = store.value;

      store.add(extra);
      store.update(extra.copyWith(name: 'Renamed'));
      expect(store.value.last.name, 'Renamed');
      expect(before, hasLength(DummyProjects.all.length));

      store.move(store.value.length - 1, 0);
      expect(store.value.first.id, 'x');

      store.remove('x');
      expect(store.value.any((project) => project.id == 'x'), isFalse);
      expect(() => store.value.add(extra), throwsUnsupportedError);
    });

    test('new ids are unique', () {
      expect(ListStore.newId(), isNot(ListStore.newId()));
    });
  });

  group('TimeText', () {
    test('reads and writes display times', () {
      expect(TimeText.parse('7:05 PM'), const TimeOfDay(hour: 19, minute: 5));
      expect(TimeText.parse('12:00 AM'), const TimeOfDay(hour: 0, minute: 0));
      expect(TimeText.parse('13:00 PM'), isNull);
      expect(TimeText.format(const TimeOfDay(hour: 0, minute: 30)), '12:30 AM');
      expect(TimeText.minutesOf('1:00 PM'), 780);
    });
  });

  group('DateFormatters', () {
    final date = DateTime(2026, 11, 5);

    test('formats the app date styles', () {
      expect(DateFormatters.monthYear(date), 'November 2026');
      expect(DateFormatters.shortMonthYear(date), 'Nov 2026');
      expect(DateFormatters.weekdayMonthDay(date), 'Thu, Nov 5');
      expect(DateFormatters.fullDay(date), 'Thu, 5 Nov 2026');
    });

    test('sameDay ignores the time of day', () {
      expect(DateFormatters.sameDay(DateTime(2026, 11, 5, 9), date), isTrue);
      expect(DateFormatters.sameDay(DateTime(2026, 11, 6), date), isFalse);
    });
  });

  group('DummyTasks', () {
    final now = DateTime(2026, 12, 9, 13);
    final tasks = DummyTasks.build(now);
    final today = DateTime(2026, 12, 9);

    test('gives the same tasks on every run', () {
      expect(DummyTasks.build(now).map((task) => task.title), [
        for (final task in tasks) task.title,
      ]);
    });

    test('covers three months back to the end of next month', () {
      final days = tasks.map((task) => task.date!);
      expect(days.reduce((a, b) => a.isBefore(b) ? a : b), DateTime(2026, 9));
      expect(
        days.reduce((a, b) => a.isAfter(b) ? a : b),
        DateTime(2027, 1, 31),
      );
    });

    test('future tasks are to do and most past ones are done', () {
      final future = tasks.where((task) => task.date!.isAfter(today));
      expect(future.every((task) => task.status == TaskStatus.todo), isTrue);
      final past = tasks.where((task) => task.date!.isBefore(today)).toList();
      final done = past.where((task) => task.status == TaskStatus.done).length;
      expect(done / past.length, greaterThan(0.8));
    });
  });
}
