import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ipad_pos_app/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory directory;
  late PosDatabase store;

  setUp(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    directory = await Directory.systemTemp.createTemp('pos_local_menu_');
    await databaseFactory.setDatabasesPath(directory.path);
    store = PosDatabase();
  });

  tearDown(() async {
    await (await store.database).close();
    await directory.delete(recursive: true);
  });

  test('local menu edits and ordering survive reopening the database',
      () async {
    final categoryId = await store.addCategory('測試類別');
    final firstId =
        await store.addProduct(name: '測試商品', price: 50, categoryId: categoryId);
    final secondId =
        await store.addProduct(name: '第二商品', price: 60, categoryId: categoryId);
    final first = (await store.products()).firstWhere((p) => p.id == firstId);
    await store.updateProduct(first,
        name: '修改後商品', price: 75, categoryId: categoryId);
    final items = (await store.products())
        .where((p) => p.categoryId == categoryId)
        .toList();
    await store.updateProductOrder(items.reversed.toList());
    await store.saveSettings(await store.settings());

    await (await store.database).close();
    store = PosDatabase();
    final saved = (await store.products())
        .where((p) => p.categoryId == categoryId)
        .toList();
    expect(saved.map((p) => p.id), [secondId, firstId]);
    expect(saved.last.name, '修改後商品');
    expect(saved.last.price, 75);

    final category =
        (await store.categories()).firstWhere((c) => c.id == categoryId);
    await store.deleteCategory(category);
    expect((await store.products()).where((p) => p.categoryId == categoryId),
        isEmpty);
  });

  test('daily order numbers increment locally and reset the next day',
      () async {
    final today = DateTime(2026, 11, 29);
    expect(await store.nextOrderNumber(today), '2611290001');
    expect(await store.nextOrderNumber(today), '2611290002');
    expect(await store.nextOrderNumber(DateTime(2026, 11, 30)), '2611300001');
  });
}
