import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:pbg_app/features/dashboard/domain/model/get_all_area_model.dart';

void main() {
  const Map<String, dynamic> apiArea = {
    "gid": "21",
    "objectid": null,
    "area_name": "Moran",
    "shape_leng": null,
    "areacode": "Moran",
    "city_id": null,
    "charge_area_id": "6",
    "subareacod": null,
    "shape_le_1": null,
    "shape_area": null,
    "ready_for_connection": "1",
    "pin_code": "785670",
    "created_at": null,
    "updated_at": null,
    "area_status": null,
  };

  test('reads pin_code from the getAllArea response', () {
    final area = GetAllAreaModel.fromJson(apiArea);

    expect(area.pinCode, "785670");
    expect(area.validPinCode, "785670");
    expect(area.toJson()["pin_code"], "785670");
  });

  test('validPinCode is null unless the value is 6 digits', () {
    for (final pin in [null, "", "  ", "78567", "7856701", "78A670"]) {
      expect(GetAllAreaModel(pinCode: pin).validPinCode, isNull,
          reason: "pin: $pin");
    }
    expect(GetAllAreaModel(pinCode: " 785670 ").validPinCode, "785670");
  });

  test('pin code survives the Hive cache', () async {
    final dir = await Directory.systemTemp.createTemp('area_hive_test');
    addTearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });
    Hive.init(dir.path);
    Hive.registerAdapter(GetAllAreaModelAdapter());

    var box = await Hive.openBox<GetAllAreaModel>('areas');
    await box.add(GetAllAreaModel.fromJson(apiArea));
    await box.close();
    box = await Hive.openBox<GetAllAreaModel>('areas');

    expect(box.values.single.validPinCode, "785670");
    expect(box.values.single.areaName, "Moran");
  });
}
