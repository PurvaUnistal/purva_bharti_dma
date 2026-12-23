import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pbg_app/ExportFile/export_file.dart';
import 'package:pbg_app/Service/api_server_dio.dart';
import 'package:pbg_app/Utils/common_widgets/res/app_config.dart';
import 'package:pbg_app/features/dashboard/domain/model/get_premise_type_model.dart';

class DashboardHelper {
  /// Normalizes dynamic API responses for `getConstant` endpoints that expect
  /// a `Map<String, dynamic>`. Decodes JSON strings and safely returns `null`
  /// for plain/empty/error strings or empty lists instead of throwing `TypeError`.
  @visibleForTesting
  static Map<String, dynamic>? parseConstantMap(
    dynamic res, {
    String tag = '',
  }) {
    dynamic normalized = res;
    if (normalized is String) {
      final trimmed = normalized.trim();
      if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') {
        return null;
      }
      try {
        normalized = jsonDecode(trimmed);
      } catch (_) {
        debugPrint("$tag non-JSON string response: $trimmed");
        return null;
      }
    }

    if (normalized is Map) {
      if (normalized['error'] == true || normalized['status'] == false) {
        debugPrint("$tag error map response: $normalized");
        return null;
      }
      final result = <String, dynamic>{};
      normalized.forEach((key, value) {
        if (key != null) {
          result[key.toString()] = value?.toString() ?? '';
        }
      });
      return result;
    }

    if (normalized is List) {
      if (normalized.isEmpty) return null;
      final result = <String, dynamic>{};
      for (final item in normalized) {
        if (item is Map && item.containsKey('key')) {
          final k = item['key']?.toString();
          if (k != null) {
            result[k] = item['value']?.toString() ?? '';
          }
        }
      }
      return result.isEmpty ? null : result;
    }

    return null;
  }

  /// Normalizes dynamic API responses for list endpoints. Decodes JSON strings,
  /// unwraps `{data: [...]}` wrappers, and returns `[]` on non-list strings/errors.
  @visibleForTesting
  static List<dynamic> parseListResponse(
    dynamic res, {
    String tag = '',
  }) {
    dynamic normalized = res;
    if (normalized is String) {
      final trimmed = normalized.trim();
      if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') {
        return <dynamic>[];
      }
      try {
        normalized = jsonDecode(trimmed);
      } catch (_) {
        debugPrint("$tag non-JSON string response: $trimmed");
        return <dynamic>[];
      }
    }

    if (normalized is List) {
      return normalized;
    }

    if (normalized is Map) {
      for (final key in const ['data', 'result', 'list', 'records', 'items']) {
        final wrapped = normalized[key];
        if (wrapped is List) {
          return wrapped;
        }
      }
      debugPrint("$tag non-list response: $normalized");
      return <dynamic>[];
    }

    return <dynamic>[];
  }

  static Future<List<T>?> _fetchConstantMapList<T>({
    required BuildContext context,
    required String urlEndPoint,
    required List<T> Function(Map<String, dynamic> mapData) mapToList,
    required Box<T>? box,
    required String tag,
  }) async {
    try {
      final res = await ApiHelperDio.getData(urlEndPoint: urlEndPoint);
      if (res == null) return null;

      final normalizedMap = parseConstantMap(res, tag: tag);
      if (normalizedMap == null) {
        return <T>[];
      }

      final List<T> response = mapToList(normalizedMap);
      if (response.isNotEmpty && box != null && box.isOpen) {
        await box.clear();
        await box.addAll(response);
      }
      return response;
    } catch (e) {
      debugPrint("$tag-->${e.toString()}");
      if (context.mounted) {
        Utils.errorSnackBar(msg: e.toString(), context: context);
      }
      return null;
    }
  }

  static Future<GetLabelModel?> getLabelApi({
    required BuildContext context,
  }) async {
    try {
      final res = await ApiHelperDio.getData(urlEndPoint: AppUrl.getLabel);
      if (res != null) {
        dynamic decoded = res;
        if (decoded is String) {
          final trimmed = decoded.trim();
          if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') {
            return null;
          }
          try {
            decoded = jsonDecode(trimmed);
          } catch (_) {
            debugPrint("GetLabelModel non-JSON string: $trimmed");
            return null;
          }
        }
        if (decoded is! Map) {
          debugPrint("GetLabelModel non-map response: $decoded");
          return null;
        }
        final map = decoded is Map<String, dynamic>
            ? decoded
            : Map<String, dynamic>.from(decoded);
        GetLabelModel response = GetLabelModel.fromJson(map);
        if (HiveDataBase.allLabelBox != null &&
            HiveDataBase.allLabelBox!.isOpen) {
          await HiveDataBase.allLabelBox!.clear();
          await HiveDataBase.allLabelBox!.add(response);
        }
        return response;
      }
    } catch (e) {
      debugPrint("GetLabelModel-->${e.toString()}");
      if (context.mounted) {
        Utils.errorSnackBar(msg: e.toString(), context: context);
      }
      return null;
    }
    return null;
  }

  static Future<List<GetNotInterestedModel>?> getNotInterestedApi({
    required BuildContext context,
  }) => _fetchConstantMapList<GetNotInterestedModel>(
    context: context,
    urlEndPoint: AppUrl.notInterested,
    mapToList: GetNotInterestedModel.mapToList,
    box: HiveDataBase.notInterestedBox,
    tag: 'GetNotInterestedModel',
  );

  static Future<List<GetInitialDepositStatusModel>?>
  getInitialDepositStatusApi({required BuildContext context}) =>
      _fetchConstantMapList<GetInitialDepositStatusModel>(
        context: context,
        urlEndPoint: AppUrl.initialDepositStatus,
        mapToList: GetInitialDepositStatusModel.mapToList,
        box: HiveDataBase.initDepositStatusBox,
        tag: 'GetInitialDepositStatusModel',
      );

  static Future<List<GetAcceptExtraFittingCostModel>?>
  getAcceptExtraFittingCostApi({required BuildContext context}) =>
      _fetchConstantMapList<GetAcceptExtraFittingCostModel>(
        context: context,
        urlEndPoint: AppUrl.acceptExtraFittingCost,
        mapToList: GetAcceptExtraFittingCostModel.mapToList,
        box: HiveDataBase.acceptExtraFittingCostBox,
        tag: 'GetAcceptExtraFittingCostModel',
      );

  static Future<List<GetAcceptConversionPolicyModel>?>
  getAcceptConversionPolicyApi({required BuildContext context}) =>
      _fetchConstantMapList<GetAcceptConversionPolicyModel>(
        context: context,
        urlEndPoint: AppUrl.acceptConversionPolicy,
        mapToList: GetAcceptConversionPolicyModel.mapToList,
        box: HiveDataBase.acceptConversionPolicyBox,
        tag: 'GetAcceptConversionPolicyModel',
      );

  static Future<List<GetAllDistrictModel>?> getAllDistrictModelApi({
    required BuildContext context,
  }) async {
    String? schema = await AppConfig.instanceInit()?.loginData.user!.schema!;
    try {
      var res = await ApiHelperDio.getData(
        urlEndPoint: AppUrl.getAllDistrict + schema,
      );
      if (res != null) {
        final rawList = parseListResponse(res, tag: 'GetAllDistrictModel');
        List<GetAllDistrictModel> list = rawList
            .whereType<Map>()
            .map<GetAllDistrictModel>(
              (json) => GetAllDistrictModel.fromJson(
                json is Map<String, dynamic>
                    ? json
                    : Map<String, dynamic>.from(json),
              ),
            )
            .toList();
        if (HiveDataBase.allDistrictBox != null &&
            HiveDataBase.allDistrictBox!.isOpen &&
            list.isNotEmpty) {
          await HiveDataBase.allDistrictBox!.clear();
          await HiveDataBase.allDistrictBox!.addAll(list);
        }

        return list;
      }
    } catch (e) {
      debugPrint("GetAllDistrictModel-->${e.toString()}");
      if (context.mounted) {
        Utils.errorSnackBar(msg: e.toString(), context: context);
      }
      return null;
    }
    return null;
  }

  static Future<List<GetResidentStatusModel>?> getResidentStatusApi({
    required BuildContext context,
  }) => _fetchConstantMapList<GetResidentStatusModel>(
    context: context,
    urlEndPoint: AppUrl.residentStatus,
    mapToList: GetResidentStatusModel.mapToList,
    box: HiveDataBase.resStatusBox,
    tag: 'GetResidentStatusModel',
  );

  static Future<List<GetModeOfDepositModel>?> getModeOfDepositApi({
    required BuildContext context,
  }) => _fetchConstantMapList<GetModeOfDepositModel>(
    context: context,
    urlEndPoint: AppUrl.modeOfDeposit,
    mapToList: GetModeOfDepositModel.mapToList,
    box: HiveDataBase.modeOfDepositBox,
    tag: 'GetModeOfDepositModel',
  );

  static Future<List<GetEBillingModel>?> getEBillingApi({
    required BuildContext context,
  }) => _fetchConstantMapList<GetEBillingModel>(
    context: context,
    urlEndPoint: AppUrl.eBilling,
    mapToList: GetEBillingModel.mapToList,
    box: HiveDataBase.eBillingBox,
    tag: 'GetEBillingModel',
  );

  static Future<List<GetKycDocModel>?> getKycDocApi({
    required BuildContext context,
  }) => _fetchConstantMapList<GetKycDocModel>(
    context: context,
    urlEndPoint: AppUrl.kycDoc,
    mapToList: GetKycDocModel.mapToList,
    box: HiveDataBase.kycDocBox,
    tag: 'GetKycDocModel',
  );

  static Future<List<GetOwnershipProofModel>?> getOwnershipProofApi({
    required BuildContext context,
  }) => _fetchConstantMapList<GetOwnershipProofModel>(
    context: context,
    urlEndPoint: AppUrl.ownershipProof,
    mapToList: GetOwnershipProofModel.mapToList,
    box: HiveDataBase.ownershipProofBox,
    tag: 'GetOwnershipProofModel',
  );

  static Future<List<GetIdentityProofModel>?> getIdentityProofApi({
    required BuildContext context,
  }) => _fetchConstantMapList<GetIdentityProofModel>(
    context: context,
    urlEndPoint: AppUrl.identityProof,
    mapToList: GetIdentityProofModel.mapToList,
    box: HiveDataBase.idProofBox,
    tag: 'GetIdentityProofModel',
  );

  static Future<List<GetGuardianTypeModel>?> getGuardianTypeApi({
    required BuildContext context,
  }) => _fetchConstantMapList<GetGuardianTypeModel>(
    context: context,
    urlEndPoint: AppUrl.guardianType,
    mapToList: GetGuardianTypeModel.mapToList,
    box: HiveDataBase.guardianTypeBox,
    tag: 'GetGuardianTypeModel',
  );

  static Future<List<GetExistingCookingFuelModel>?> getExistingCookingFuelApi({
    required BuildContext context,
  }) => _fetchConstantMapList<GetExistingCookingFuelModel>(
    context: context,
    urlEndPoint: AppUrl.existingCookingFuel,
    mapToList: GetExistingCookingFuelModel.mapToList,
    box: HiveDataBase.cookingFuelBox,
    tag: 'GetExistingCookingFuelModel',
  );

  static Future<List<GetSocietyAllowModel>?> getSocietyAllowApi({
    required BuildContext context,
  }) => _fetchConstantMapList<GetSocietyAllowModel>(
    context: context,
    urlEndPoint: AppUrl.societyAllow,
    mapToList: GetSocietyAllowModel.mapToList,
    box: HiveDataBase.societyAllowBox,
    tag: 'GetSocietyAllowModel',
  );

  static Future<List<GetPremiseTypeModel>?> getPremiseTypeApi({
    required BuildContext context,
  }) => _fetchConstantMapList<GetPremiseTypeModel>(
    context: context,
    urlEndPoint: AppUrl.premiseType,
    mapToList: GetPremiseTypeModel.mapToList,
    box: HiveDataBase.premiseTypeBox,
    tag: 'GetPremiseTypeModel',
  );

  static Future<List<GetPropertyClassModel>?> getPropertyClassApi({
    required BuildContext context,
  }) async {
    String? schema = await AppConfig.instanceInit()?.loginData.user!.schema!;
    try {
      var res = await ApiHelperDio.getData(
        urlEndPoint: AppUrl.getPropertyClass + schema,
      );
      if (res != null) {
        final rawList = parseListResponse(res, tag: 'GetPropertyClassModel');
        List<GetPropertyClassModel> list = rawList
            .whereType<Map>()
            .map<GetPropertyClassModel>(
              (json) => GetPropertyClassModel.fromJson(
                json is Map<String, dynamic>
                    ? json
                    : Map<String, dynamic>.from(json),
              ),
            )
            .toList();
        if (list.isNotEmpty) {
          if (HiveDataBase.proClassBox != null &&
              HiveDataBase.proClassBox!.isOpen) {
            await HiveDataBase.proClassBox!.clear();
            await HiveDataBase.proClassBox!.addAll(list);
          }
        }
        return list;
      }
    } catch (e) {
      debugPrint("GetPropertyClassModel-->${e.toString()}");
      if (context.mounted) {
        Utils.errorSnackBar(msg: e.toString(), context: context);
      }
      return null;
    }
    return null;
  }

  static Future<List<GetPropertyCategoryModel>?> getPropertyCategoryApi({
    required BuildContext context,
  }) async {
    String? schema = await AppConfig.instanceInit()?.loginData.user!.schema!;
    try {
      var res = await ApiHelperDio.getData(
        urlEndPoint: AppUrl.getPropertyCategory + schema,
      );
      if (res != null) {
        final rawList = parseListResponse(res, tag: 'GetPropertyCategoryModel');
        List<GetPropertyCategoryModel> list = rawList
            .whereType<Map>()
            .map<GetPropertyCategoryModel>(
              (json) => GetPropertyCategoryModel.fromJson(
                json is Map<String, dynamic>
                    ? json
                    : Map<String, dynamic>.from(json),
              ),
            )
            .toList();
        if (list.isNotEmpty) {
          if (HiveDataBase.proCateBox != null &&
              HiveDataBase.proCateBox!.isOpen) {
            await HiveDataBase.proCateBox!.clear();
            await HiveDataBase.proCateBox!.addAll(list);
          }
        }
        return list;
      }
    } catch (e) {
      debugPrint("GetPropertyCategoryModel-->${e.toString()}");
      if (context.mounted) {
        Utils.errorSnackBar(msg: e.toString(), context: context);
      }
      return null;
    }
    return null;
  }

  static Future<List<GetAllAreaModel>?> getAllAreaApi({
    required BuildContext context,
  }) async {
    String? schema = await AppConfig.instanceInit()?.loginData.user!.schema!;
    try {
      var res = await ApiHelperDio.getData(
        urlEndPoint: AppUrl.getAllArea + schema,
      );
      if (res != null) {
        final rawList = parseListResponse(res, tag: 'GetAllAreaModel');
        List<GetAllAreaModel> list = rawList
            .whereType<Map>()
            .map<GetAllAreaModel>(
              (json) => GetAllAreaModel.fromJson(
                json is Map<String, dynamic>
                    ? json
                    : Map<String, dynamic>.from(json),
              ),
            )
            .toList();
        if (list.isNotEmpty) {
          if (HiveDataBase.allAreaBox != null &&
              HiveDataBase.allAreaBox!.isOpen) {
            await HiveDataBase.allAreaBox!.clear();
            await HiveDataBase.allAreaBox!.addAll(list);
          }
        }
        return list;
      }
    } catch (e) {
      debugPrint("GetAllAreaModel-->${e.toString()}");
      if (context.mounted) {
        Utils.errorSnackBar(msg: e.toString(), context: context);
      }
      return null;
    }
    return null;
  }

  static Future<List<GetChargeAreaListModel>?> getChargeAreaListApi({
    required BuildContext context,
  }) async {
    String? schema = await AppConfig.instanceInit()?.loginData.user!.schema!;
    try {
      var res = await ApiHelperDio.getData(
        urlEndPoint: AppUrl.getChargeAreaList + schema,
      );
      if (res != null) {
        final rawList = parseListResponse(res, tag: 'GetChargeAreaListModel');
        List<GetChargeAreaListModel> list = rawList
            .whereType<Map>()
            .map<GetChargeAreaListModel>(
              (json) => GetChargeAreaListModel.fromJson(
                json is Map<String, dynamic>
                    ? json
                    : Map<String, dynamic>.from(json),
              ),
            )
            .toList();
        if (list.isNotEmpty) {
          if (HiveDataBase.chargeAreaListBox != null &&
              HiveDataBase.chargeAreaListBox!.isOpen) {
            await HiveDataBase.chargeAreaListBox!.clear();
            await HiveDataBase.chargeAreaListBox!.addAll(list);
          }
        }
        return list;
      }
    } catch (e) {
      debugPrint("GetChargeAreaListModel-->${e.toString()}");
      if (context.mounted) {
        Utils.errorSnackBar(msg: e.toString(), context: context);
      }
      return null;
    }
    return null;
  }

  static Future<List<GetAllDepositOfflineModel>?> getAllDepositOfflineApi({
    required BuildContext context,
  }) async {
    String? schema = await AppConfig.instanceInit()?.loginData.user!.schema!;
    try {
      var res = await ApiHelperDio.getData(
        urlEndPoint: AppUrl.getAllDepositOffline + schema,
      );
      if (res != null) {
        final rawList = parseListResponse(
          res,
          tag: 'GetAllDepositOfflineModel',
        );
        List<GetAllDepositOfflineModel> list = rawList
            .whereType<Map>()
            .map<GetAllDepositOfflineModel>(
              (json) => GetAllDepositOfflineModel.fromJson(
                json is Map<String, dynamic>
                    ? json
                    : Map<String, dynamic>.from(json),
              ),
            )
            .toList();
        if (list.isNotEmpty) {
          if (HiveDataBase.allDepositOfflineBox != null &&
              HiveDataBase.allDepositOfflineBox!.isOpen) {
            await HiveDataBase.allDepositOfflineBox!.clear();
            await HiveDataBase.allDepositOfflineBox!.addAll(list);
          }
        }
        return list;
      }
    } catch (e) {
      debugPrint("GetAllDepositOfflineModel-->${e.toString()}");
      if (context.mounted) {
        Utils.errorSnackBar(msg: e.toString(), context: context);
      }
      return null;
    }
    return null;
  }

  static Future<List<String>?> getBankNameListApi({
    required BuildContext context,
  }) async {
    try {
      var res = await ApiHelperDio.getData(urlEndPoint: AppUrl.getAllBanks);
      if (res != null) {
        final rawList = parseListResponse(res, tag: 'getAllBanksBox');
        List<String> response = rawList.map((e) => e.toString()).toList();
        if (response.isNotEmpty) {
          if (HiveDataBase.getAllBanksBox != null &&
              HiveDataBase.getAllBanksBox!.isOpen) {
            await HiveDataBase.getAllBanksBox!.clear();
            await HiveDataBase.getAllBanksBox!.addAll(response);
          }
        }
        return response;
      }
    } catch (e) {
      debugPrint("getAllBanksBox-->${e.toString()}");
      if (context.mounted) {
        Utils.errorSnackBar(msg: e.toString(), context: context);
      }
      return null;
    }
    return null;
  }

  // static Future<File?> cameraCapture() async {
  //   await Permission.camera.request();
  //   final XFile? file = await ImagePicker().pickImage(
  //     source: ImageSource.camera,
  //     imageQuality: 50,
  //     maxHeight: 900,
  //     maxWidth: 1000,
  //   );
  //   File files = File(file!.path);
  //   return files;
  // }
  //
  // static Future<File?> galleryCapture() async {
  //   await Permission.storage.request();
  //   final XFile? file = await ImagePicker().pickImage(
  //     source: ImageSource.gallery,
  //     imageQuality: 50,
  //     maxHeight: 900,
  //     maxWidth: 1000,
  //   );
  //   File files = File(file!.path);
  //   return files;
  // }

  static Future<Position?> getCurrentLocation() async {
    await Geolocator.requestPermission();
    await Permission.locationAlways.request();
    if (Platform.isAndroid) {
      Position position = await Geolocator.getCurrentPosition(

        desiredAccuracy: LocationAccuracy.high,
        forceAndroidLocationManager: true,
        locationSettings: LocationSettings(),
        // locationSettings:
        //     Platform.isAndroid
        //         ? AndroidSettings(
        //           accuracy: LocationAccuracy.high,
        //           forceLocationManager: true,
        //         )
        //         : AppleSettings(
        //           accuracy: LocationAccuracy.high,
        //           pauseLocationUpdatesAutomatically: true,
        //         ),
      );
      log('latitude : ${position.latitude} longitude : ${position.longitude}');
      return position;
    }
    return null;
  }

  static Future<bool> isInternetConnected() async {
    bool isConnect = false;
    try {
      final result = await InternetAddress.lookup('google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        isConnect = true;
      }
    } on SocketException catch (_) {}

    return isConnect;
  }
}