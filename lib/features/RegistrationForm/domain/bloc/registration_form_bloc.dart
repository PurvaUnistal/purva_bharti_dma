import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pbg_app/ExportFile/export_file.dart';
import 'package:pbg_app/Utils/common_widgets/Image/media_picker_helper.dart';
import 'package:pbg_app/Utils/common_widgets/Image/photo_upload_widget.dart';
import 'package:pbg_app/Utils/common_widgets/res/app_config.dart';
import 'package:pbg_app/Utils/common_widgets/res/app_navigator.dart';
import 'package:pbg_app/Utils/common_widgets/res/enums.dart';
import 'package:pbg_app/features/RegistrationForm/helper/registration_sync_service.dart';
import 'package:pbg_app/features/RegistrationForm/presentation/widgets/DepositOfflinePop.dart';
import 'package:pbg_app/features/RegistrationForm/presentation/widgets/pop_widget.dart';
import 'package:pbg_app/features/dashboard/domain/model/get_premise_type_model.dart';

class RegistrationFormBloc
    extends Bloc<RegistrationFormEvent, RegistrationFormState> {
  RegistrationFormBloc() : super(RegistrationFormInitialState()) {
    on<RegistrationFormPageLoadEvent>(_pageLoad);
    on<RegistrationFormSetInterestValue>(_setInterestValue);
    on<RegistrationFormSetConversionPolicyValue>(_setConversionPolicyValue);
    on<RegistrationFormSetExtraFittingValue>(_setExtraFittingValue);
    on<RegistrationFormSetSocietyAllowValue>(_setSocietyAllowValue);
    on<RegistrationFormSetChargeAreaValue>(_setChargeAreaValue);
    on<RegistrationFormSetAreaValue>(_setAreaValue);
    on<RegistrationFormSetGuardianTypeValue>(_setGuardianTypeValue);
    on<RegistrationFormSetPropertyCategoryValue>(_setPropertyCategoryValue);
    on<RegistrationFormSetPropertyClassValue>(_setPropertyClassValue);
    on<RegistrationFormSetDistrictValue>(_setDistrictValue);
    on<RegistrationFormSetLocation>(_btnLocation);
    on<RegistrationFormSetResidentStatusValue>(_setResidentStatusValue);
    on<RegistrationFormSetExistingCookingFuelValue>(_setExistingCookingFuelValue);
    on<RegistrationFormSetKycDoc1Value>(_setKycDoc1Value);
    on<RegistrationFormSetKycDoc2Value>(_setKycDoc2Value);
    on<RegistrationFormSetKycDoc3Value>(_setKycDoc3Value);
    on<RegistrationFormSetPreferredBillValue>(_setPreferredBillValue);
    on<RegistrationFormSetCustBankNameValue>(_setCustBankNameValue);
    on<RegistrationFormSetPaymentBankNameValue>(_setPaymentBankNameValue);
    on<RegistrationFormSetInitialDepositStatusValue>(_setInitialDepositStatusValue);
    on<RegistrationFormSchemeTypeValue>(_setSchemeTypeValue);
    on<RegistrationFormSetModeDepositValue>(_setModeDepositValue);
    on<RegistrationFormSetChequeDateEvent>(_setChequeDate);
    on<SelectIdFrontCameraCapture>(_selectIdFrontCameraCapture);
    on<SelectIdFrontGalleryCapture>(_selectIdFrontGalleryCapture);
    on<SelectIdBackCameraCapture>(_selectIdBackCameraCapture);
    on<SelectIdBackGalleryCapture>(_selectIdBackGalleryCapture);
    on<SelectAddFrontCameraCapture>(_selectAddFrontCameraCapture);
    on<SelectAddFrontGalleryCapture>(_selectAddFrontGalleryCapture);
    on<SelectAddBackCameraCapture>(_selectAddBackCameraCapture);
    on<SelectAddBackGalleryCapture>(_selectAddBackGalleryCapture);
    on<SelectNocDocCameraCapture>(_selectNocDocCameraCapture);
    on<SelectNocDocBackGalleryCapture>(_selectNocDocBackGalleryCapture);
    on<SelectCustomerCameraCapture>(_selectCustomerCameraCapture);
    on<SelectCustomerGalleryCapture>(_selectCustomerGalleryCapture);
    on<SelectHouseCameraCapture>(_selectHouseCameraCapture);
    on<SelectHouseGalleryCapture>(_selectHouseGalleryCapture);
    on<SelectChqCameraCapture>(_selectChqCameraCapture);
    on<SelectChqGalleryCapture>(_selectChqGalleryCapture);
    on<SelectAgreementCopyCameraCapture>(_selectAgreementCopyCameraCapture);
    on<SelectAgreementCopyGalleryCapture>(_selectAgreementCopyGalleryCapture);
    on<SelectAgreementCopyFile>(_selectAgreementCopyFile);
    on<SchemeTypeDetailEvent>(_selectSchemeTypeDetail);
    on<RegistrationFormPreviewPageEvent>(_previewPage);
    on<RegistrationFormSaveLocalDataEvent>(_saveLocalData);
    on<UpdateLocalDataEvent>(_updateLocalDataEvent);
    on<RegistrationFormSelectDateEvent>(_selectDate);
    on<RegistrationFormSelectAgreementDateEvent>(_selectAgreementDate);
    on<RegistrationFormSetPremiseTypeValue>(_premiseType);
    on<RegistrationFormIsAadhaarEvent>(_isAadhaar);
  }

  bool isUpdate = false;
  int index = 0;
  bool isPageLoader = false;
  bool isPreviewLoader = false;
  bool isSaveLoader = false;
  bool isLocationLoader = false;

  /// true  -> Aadhaar number is masked (**** **** 1234)
  /// false -> Aadhaar number is visible and editable
  bool isAadhaar = false;

  /// clientRequestId of the Hive record being edited.
  /// It is created ONCE when the record is first saved and never changes
  /// while the record is edited and saved again.
  String? editingClientRequestId;

  SaveRegistrationFormModel localData = SaveRegistrationFormModel();

  GetChargeAreaListModel chargeAreaValue = GetChargeAreaListModel();
  GetAllAreaModel areaValue = GetAllAreaModel();
  GetPropertyCategoryModel propertyCategoryValue = GetPropertyCategoryModel();
  GetPropertyClassModel propertyClassValue = GetPropertyClassModel();
  GetAllDistrictModel allDistrictValue = GetAllDistrictModel();
  GetAllDepositOfflineModel schemeTypeValue = GetAllDepositOfflineModel();
  GetNotInterestedModel registrationTypeValue = GetNotInterestedModel();
  GetAcceptConversionPolicyModel conversionPolicyValue =
  GetAcceptConversionPolicyModel();
  GetAcceptExtraFittingCostModel extraFittingValue =
  GetAcceptExtraFittingCostModel();
  GetSocietyAllowModel societyAllowValue = GetSocietyAllowModel();
  GetGuardianTypeModel guardianTypeValue = GetGuardianTypeModel();
  GetResidentStatusModel residentStatusValue = GetResidentStatusModel();
  GetExistingCookingFuelModel existingCookingFuelValue =
  GetExistingCookingFuelModel();
  GetIdentityProofModel identityProofValue = GetIdentityProofModel();
  GetOwnershipProofModel kycDoc2Value = GetOwnershipProofModel();
  GetKycDocModel kycDoc3Value = GetKycDocModel();
  GetEBillingModel preferredBillValue = GetEBillingModel();
  String custBankNameValue = "";
  String paymentBankNameValue = "";
  GetInitialDepositStatusModel initialDepositStatusValue =
  GetInitialDepositStatusModel();
  GetModeOfDepositModel modeDepositValue = GetModeOfDepositModel();

  GetLabelModel getLabelModel = GetLabelModel();
  GetNotInterestedModel getNotInterestedModel = GetNotInterestedModel();
  GetInitialDepositStatusModel getInitialDepositStatusModel =
  GetInitialDepositStatusModel();
  GetAcceptExtraFittingCostModel getAcceptExtraFittingCostModel =
  GetAcceptExtraFittingCostModel();
  GetAcceptConversionPolicyModel getAcceptConversionPolicyModel =
  GetAcceptConversionPolicyModel();
  GetResidentStatusModel getResidentStatusModel = GetResidentStatusModel();
  GetModeOfDepositModel getModeOfDepositModel = GetModeOfDepositModel();
  GetEBillingModel getEBillingModel = GetEBillingModel();
  GetAllDepositOfflineModel getAllDepositOfflineModel =
  GetAllDepositOfflineModel();
  GetKycDocModel getKycDocModel = GetKycDocModel();
  GetOwnershipProofModel getOwnershipProofModel = GetOwnershipProofModel();
  GetIdentityProofModel getIdentityProofModel = GetIdentityProofModel();
  GetGuardianTypeModel getGuardianTypeModel = GetGuardianTypeModel();
  GetExistingCookingFuelModel getExistingCookingFuelModel =
  GetExistingCookingFuelModel();
  GetSocietyAllowModel getSocietyAllowModel = GetSocietyAllowModel();
  BankNameListModel bankNameListModel = BankNameListModel();
  GetPremiseTypeModel premiseTypeValue = GetPremiseTypeModel();

  List<GetLabelModel> listOfAllLabel = [];
  List<GetNotInterestedModel> listOfRegistrationType = [];
  List<GetInitialDepositStatusModel> listOfInitialDepositStatus = [];
  List<GetAcceptExtraFittingCostModel> listOfExtraFittingCost = [];
  List<GetAcceptConversionPolicyModel> listOfConversionPolicy = [];
  List<GetAllDistrictModel> listOfAllDistrict = [];
  List<GetResidentStatusModel> listOfResidentStatus = [];
  List<GetModeOfDepositModel> listOfModeOfDeposit = [];
  List<GetEBillingModel> listOfEBilling = [];
  List<GetKycDocModel> listOfKycDoc = [];
  List<GetOwnershipProofModel> listOfOwnershipProof = [];
  List<GetIdentityProofModel> listOfIdentityProof = [];
  List<GetGuardianTypeModel> listOfGuardianType = [];
  List<GetExistingCookingFuelModel> listOfCookingFuel = [];
  List<GetSocietyAllowModel> listOfSocietyAllow = [];
  List<GetPropertyClassModel> listOfProClass = [];
  List<GetPropertyCategoryModel> listOfProCategory = [];
  List<GetAllAreaModel> listOfAllArea = [];
  List<GetChargeAreaListModel> listOfChargeArea = [];
  List<GetAllDepositOfflineModel> listOfDepositOffline = [];
  List<String> listOfCustBankName = [];
  List<String> paymentBankNameList = [];
  List<GetPremiseTypeModel> listOfPremiseType = [];

  File customerConsent = File("");
  File canceledCheque = File("");
  File idFrontPath = File("");
  File idBackPath = File("");
  File addFrontPath = File("");
  File addBackPath = File("");
  File nocDocPath = File("");
  File nocFrontPath = File("");
  File nocBackPath = File("");
  File uploadCustomerPath = File("");
  File uploadHousePath = File("");
  File ownerConsentPath = File("");
  File customerConsentPath = File("");
  File cancelChequePath = File("");
  File chequePath = File("");

  String schemeMonth = "";
  String equipmentAmt = "";
  String gasAmt = "";
  String firstDeposit = "";

  TextEditingController reasonRegistrationController = TextEditingController();
  TextEditingController dobController = TextEditingController();
  TextEditingController doorNumberController = TextEditingController();
  TextEditingController floorNumberController = TextEditingController();
  TextEditingController wardNumberController = TextEditingController();
  TextEditingController premiseTypeController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController altMobileController = TextEditingController();
  TextEditingController firstController = TextEditingController();
  TextEditingController middleController = TextEditingController();
  TextEditingController lastController = TextEditingController();
  File agreementCopyPath = File("");
  TextEditingController agreementDateController = TextEditingController();
  TextEditingController guardianNameController = TextEditingController();
  TextEditingController emailIdController = TextEditingController();
  TextEditingController buildingNumberController = TextEditingController();
  TextEditingController houseNumberController = TextEditingController();
  TextEditingController colonyController = TextEditingController();
  TextEditingController streetController = TextEditingController();
  TextEditingController townController = TextEditingController();
  TextEditingController pinCodeController = TextEditingController();
  TextEditingController numberKitchenController = TextEditingController(text: "1");
  TextEditingController numberBathroomController = TextEditingController(text: "1");
  TextEditingController familyMemberController = TextEditingController(text: "4");
  TextEditingController nearestLandmarkController = TextEditingController();

  /// Real ID proof number (always send THIS to the API / Hive).
  TextEditingController kyc1NumberController = TextEditingController();

  /// Display-only controller holding "**** **** 1234".
  TextEditingController kyc1MaskedController = TextEditingController();

  TextEditingController kyc2NumberController = TextEditingController();
  TextEditingController kyc3NumberController = TextEditingController();
  TextEditingController custBankAccNumberController = TextEditingController();
  TextEditingController custIfscCodeController = TextEditingController();
  TextEditingController custBankAddController = TextEditingController();
  TextEditingController reasonDepositStsController = TextEditingController();
  TextEditingController schemeAmountController = TextEditingController();
  TextEditingController chequeNoController = TextEditingController();
  TextEditingController chequeDateController = TextEditingController();
  TextEditingController chequeAccountNoController = TextEditingController();
  TextEditingController chequeMicrNoController = TextEditingController();
  TextEditingController latController = TextEditingController();
  TextEditingController longController = TextEditingController();

  // ---------------------------------------------------------------------------
  // Aadhaar masking helpers
  // ---------------------------------------------------------------------------

  /// True when the selected ID proof is Aadhaar ("Aadhar"/"Aadhaar", any case).
  bool get isAadhaarSelected {
    final value = (identityProofValue.value ?? "").toLowerCase().trim();
    return value.startsWith("aadha");
  }

  /// "123412341234" -> "**** **** 1234"
  static String maskAadhaar(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length <= 4) return digits;
    return '**** **** ${digits.substring(digits.length - 4)}';
  }

  // ---------------------------------------------------------------------------
  // PAGE LOAD (new form AND edit run here, in order)
  // ---------------------------------------------------------------------------

  /// FIX: Page load and edit used to be two events that ran at the same time.
  /// The edit could read empty dropdown lists, and then _setDependentData()
  /// and _setLocation() overwrote the edited values. Now the lists are loaded
  /// first and the saved record is filled in afterwards, in one handler.
  _pageLoad(RegistrationFormPageLoadEvent event, emit) async {
    emit(RegistrationFormInitialState());
    _initializeStateVariables();
    _resetControllers();
    _initializeFilePaths();
    await _fetchHiveData();
    _setDependentData();

    if (event.isUpdate && event.updatedModel != null) {
      isUpdate = true;
      index = event.index;
      localData = event.updatedModel!;

      // Same id for the whole life of the record.
      editingClientRequestId = localData.clientRequestId;
      // Stop auto-sync from uploading this record while it is being edited.
      RegistrationSyncService.instance.pausedRequestId = editingClientRequestId;

      _populateFromLocal(localData);
      // Lat/long come from the saved record, so _setLocation is not called.
    } else {
      await _setLocation(context: event.context);
    }

    _eventCompleted(emit);
  }

  void _initializeStateVariables() {
    isUpdate = false;
    index = 0;
    isPageLoader = false;
    isPreviewLoader = false;
    isSaveLoader = false;
    isLocationLoader = false;
    isAadhaar = false;
    editingClientRequestId = null;
    RegistrationSyncService.instance.pausedRequestId = null;
    localData = SaveRegistrationFormModel();

    schemeMonth = "";
    equipmentAmt = "";
    gasAmt = "";
    firstDeposit = "";

    chargeAreaValue = GetChargeAreaListModel();
    areaValue = GetAllAreaModel();
    propertyCategoryValue = GetPropertyCategoryModel();
    propertyClassValue = GetPropertyClassModel();
    allDistrictValue = GetAllDistrictModel();
    schemeTypeValue = GetAllDepositOfflineModel();
    registrationTypeValue = GetNotInterestedModel();
    conversionPolicyValue = GetAcceptConversionPolicyModel();
    extraFittingValue = GetAcceptExtraFittingCostModel();
    societyAllowValue = GetSocietyAllowModel();
    guardianTypeValue = GetGuardianTypeModel();
    residentStatusValue = GetResidentStatusModel();
    existingCookingFuelValue = GetExistingCookingFuelModel();
    identityProofValue = GetIdentityProofModel();
    kycDoc2Value = GetOwnershipProofModel();
    kycDoc3Value = GetKycDocModel();
    preferredBillValue = GetEBillingModel();
    custBankNameValue = "";
    paymentBankNameValue = "";
    initialDepositStatusValue = GetInitialDepositStatusModel();
    modeDepositValue = GetModeOfDepositModel();
    premiseTypeValue = GetPremiseTypeModel();

    listOfAllLabel = [];
    listOfRegistrationType = [];
    listOfInitialDepositStatus = [];
    listOfExtraFittingCost = [];
    listOfConversionPolicy = [];
    listOfAllDistrict = [];
    listOfResidentStatus = [];
    listOfModeOfDeposit = [];
    listOfEBilling = [];
    listOfKycDoc = [];
    listOfOwnershipProof = [];
    listOfIdentityProof = [];
    listOfGuardianType = [];
    listOfCookingFuel = [];
    listOfSocietyAllow = [];
    listOfProClass = [];
    listOfProCategory = [];
    listOfAllArea = [];
    listOfChargeArea = [];
    listOfDepositOffline = [];
    listOfCustBankName = [];
    paymentBankNameList = [];
    listOfPremiseType = [];
  }

  void _resetControllers() {
    reasonRegistrationController.text = "";
    dobController.text = "";
    doorNumberController.text = "";
    floorNumberController.text = "";
    wardNumberController.text = "";
    premiseTypeController.text = "";
    mobileController.text = "";
    altMobileController.text = "";
    firstController.text = "";
    middleController.text = "";
    lastController.text = "";
    agreementCopyPath = File("");
    agreementDateController.text = "";
    guardianNameController.text = "";
    emailIdController.text = "";
    buildingNumberController.text = "";
    houseNumberController.text = "";
    colonyController.text = "";
    streetController.text = "";
    townController.text = "";
    pinCodeController.text = "";
    numberKitchenController.text = "1";
    numberBathroomController.text = "1";
    familyMemberController.text = "4";
    nearestLandmarkController.text = "";
    kyc1NumberController.text = "";
    kyc1MaskedController.text = "";
    kyc2NumberController.text = "";
    kyc3NumberController.text = "";
    custBankAccNumberController.text = "";
    custIfscCodeController.text = "";
    custBankAddController.text = "";
    reasonDepositStsController.text = "";
    schemeAmountController.text = "";
    chequeNoController.text = "";
    chequeDateController.text = DateFormat('dd-MM-yyyy').format(DateTime.now());
    chequeAccountNoController.text = "";
    chequeMicrNoController.text = "";
    latController.text = "";
    longController.text = "";
  }

  void _initializeFilePaths() {
    idBackPath = File("");
    idFrontPath = File("");
    addBackPath = File("");
    addFrontPath = File("");
    nocDocPath = File("");
    nocFrontPath = File("");
    nocBackPath = File("");
    uploadCustomerPath = File("");
    uploadHousePath = File("");
    ownerConsentPath = File("");
    customerConsentPath = File("");
    cancelChequePath = File("");
    chequePath = File("");
    canceledCheque = File("");
    customerConsent = File("");
  }

  Future<void> _fetchHiveData() async {
    listOfAllLabel = HiveDataBase.allLabelBox?.values.toSet().toList() ?? [];
    listOfRegistrationType =
        HiveDataBase.notInterestedBox?.values.toSet().toList() ?? [];
    listOfInitialDepositStatus =
        HiveDataBase.initDepositStatusBox?.values.toSet().toList() ?? [];
    listOfExtraFittingCost =
        HiveDataBase.acceptExtraFittingCostBox?.values.toSet().toList() ?? [];
    listOfConversionPolicy =
        HiveDataBase.acceptConversionPolicyBox?.values.toSet().toList() ?? [];
    listOfAllDistrict =
        HiveDataBase.allDistrictBox?.values.toSet().toList() ?? [];
    listOfResidentStatus =
        HiveDataBase.resStatusBox?.values.toSet().toList() ?? [];
    listOfModeOfDeposit =
        HiveDataBase.modeOfDepositBox?.values.toSet().toList() ?? [];
    listOfEBilling = HiveDataBase.eBillingBox?.values.toSet().toList() ?? [];
    listOfKycDoc = HiveDataBase.kycDocBox?.values.toSet().toList() ?? [];
    listOfOwnershipProof =
        HiveDataBase.ownershipProofBox?.values.toSet().toList() ?? [];
    listOfIdentityProof =
        HiveDataBase.idProofBox?.values.toSet().toList() ?? [];
    listOfGuardianType =
        HiveDataBase.guardianTypeBox?.values.toSet().toList() ?? [];
    listOfCookingFuel =
        HiveDataBase.cookingFuelBox?.values.toSet().toList() ?? [];
    listOfSocietyAllow =
        HiveDataBase.societyAllowBox?.values.toSet().toList() ?? [];
    listOfProClass = HiveDataBase.proClassBox?.values.toSet().toList() ?? [];
    listOfProCategory = HiveDataBase.proCateBox?.values.toSet().toList() ?? [];
    listOfChargeArea =
        HiveDataBase.chargeAreaListBox?.values.toSet().toList() ?? [];
    listOfCustBankName =
        HiveDataBase.getAllBanksBox?.values.toSet().toList() ?? [];
    paymentBankNameList =
        HiveDataBase.getAllBanksBox?.values.toSet().toList() ?? [];
    listOfPremiseType =
        HiveDataBase.premiseTypeBox?.values.toSet().toList() ?? [];
  }

  void _setDependentData() {
    if (listOfInitialDepositStatus.isNotEmpty) {
      initialDepositStatusValue = listOfInitialDepositStatus.first;
    }
    if (listOfRegistrationType.isNotEmpty) {
      registrationTypeValue = listOfRegistrationType.first;
    }
    if (listOfConversionPolicy.isNotEmpty) {
      conversionPolicyValue = listOfConversionPolicy.first;
    }
    if (listOfExtraFittingCost.isNotEmpty) {
      extraFittingValue = listOfExtraFittingCost.first;
    }
    if (listOfSocietyAllow.isNotEmpty) {
      societyAllowValue = listOfSocietyAllow.first;
    }
    if (listOfGuardianType.isNotEmpty) {
      guardianTypeValue = listOfGuardianType.first;
    }
    if (listOfProCategory.isNotEmpty) {
      propertyCategoryValue = listOfProCategory.first;
    }
    if (listOfProClass.isNotEmpty) {
      propertyClassValue = listOfProClass.first;
    }
    if (listOfCookingFuel.isNotEmpty) {
      existingCookingFuelValue = listOfCookingFuel.first;
    }
    if (listOfIdentityProof.isNotEmpty) {
      identityProofValue = listOfIdentityProof.first;
    }
    if (listOfOwnershipProof.isNotEmpty) {
      kycDoc2Value = listOfOwnershipProof.first;
    }
    if (listOfKycDoc.isNotEmpty) {
      kycDoc3Value = listOfKycDoc.first;
    }
    if (listOfEBilling.isNotEmpty) {
      preferredBillValue = listOfEBilling.first;
    }
    if (propertyCategoryValue.id != null) {
      listOfDepositOffline = HiveDataBase.allDepositOfflineBox?.values
          .where((element) =>
      element.propertyCategoryId == propertyCategoryValue.id)
          .toSet()
          .toList() ??
          [];
    }
  }

  // ---------------------------------------------------------------------------
  // FILL THE FORM FROM A SAVED (HIVE) RECORD
  // ---------------------------------------------------------------------------

  void _populateFromLocal(SaveRegistrationFormModel data) {
    registrationTypeValue = (data.registrationType ?? "").isNotEmpty
        ? listOfRegistrationType.firstWhere(
          (e) => e.key == data.registrationType,
      orElse: () => GetNotInterestedModel(),
    )
        : GetNotInterestedModel();

    conversionPolicyValue = data.acceptConversionPolicy != null
        ? listOfConversionPolicy.firstWhere(
          (e) => e.key == data.acceptConversionPolicy,
      orElse: () => GetAcceptConversionPolicyModel(),
    )
        : GetAcceptConversionPolicyModel();

    propertyClassValue = data.propertyClassId != null
        ? listOfProClass.firstWhere(
          (e) => e.id == data.propertyClassId,
      orElse: () => GetPropertyClassModel(),
    )
        : GetPropertyClassModel();

    propertyCategoryValue = data.propertyCategoryId != null
        ? listOfProCategory.firstWhere(
          (e) => e.id == data.propertyCategoryId,
      orElse: () => GetPropertyCategoryModel(),
    )
        : GetPropertyCategoryModel();

    final List<GetAllDepositOfflineModel> depositList =
        HiveDataBase.allDepositOfflineBox?.values.toSet().toList() ?? [];
    listOfDepositOffline = depositList
        .where((e) => propertyCategoryValue.id == e.propertyCategoryId)
        .toList();

    extraFittingValue = (data.acceptExtraFittingCost ?? "").isNotEmpty
        ? listOfExtraFittingCost.firstWhere(
          (e) => e.key == data.acceptExtraFittingCost,
      orElse: () => GetAcceptExtraFittingCostModel(),
    )
        : GetAcceptExtraFittingCostModel();

    societyAllowValue = (data.societyAllowedMdpe ?? "").isNotEmpty
        ? listOfSocietyAllow.firstWhere(
          (e) => e.key == data.societyAllowedMdpe,
      orElse: () => GetSocietyAllowModel(),
    )
        : GetSocietyAllowModel();

    guardianTypeValue = (data.guardianType ?? "").isNotEmpty
        ? listOfGuardianType.firstWhere(
          (e) => e.key == data.guardianType,
      orElse: () => GetGuardianTypeModel(),
    )
        : GetGuardianTypeModel();

    preferredBillValue = (data.eBillingModel ?? "").isNotEmpty
        ? listOfEBilling.firstWhere(
          (e) => e.key == data.eBillingModel,
      orElse: () => GetEBillingModel(),
    )
        : GetEBillingModel();

    allDistrictValue = (data.districtId ?? "").isNotEmpty
        ? listOfAllDistrict.firstWhere(
          (e) => e.id == data.districtId,
      orElse: () => GetAllDistrictModel(),
    )
        : GetAllDistrictModel();

    initialDepositStatusValue = listOfInitialDepositStatus.firstWhere(
          (e) => e.key == data.initialDepositeStatus,
      orElse: () => GetInitialDepositStatusModel(),
    );

    modeDepositValue = (data.modeOfDeposite ?? "").isNotEmpty
        ? listOfModeOfDeposit.firstWhere(
          (e) => e.key == data.modeOfDeposite,
      orElse: () => GetModeOfDepositModel(),
    )
        : GetModeOfDepositModel();

    schemeTypeValue = (data.schemeType ?? "").isNotEmpty
        ? listOfDepositOffline.firstWhere(
          (e) => e.depositTypesId == data.schemeType,
      orElse: () => GetAllDepositOfflineModel(),
    )
        : GetAllDepositOfflineModel();

    identityProofValue = (data.kycDocument1 ?? "").isNotEmpty
        ? listOfIdentityProof.firstWhere(
          (e) => e.key == data.kycDocument1,
      orElse: () => GetIdentityProofModel(),
    )
        : GetIdentityProofModel();

    kycDoc2Value = (data.kycDocument2 ?? "").isNotEmpty
        ? listOfOwnershipProof.firstWhere(
          (e) => e.key == data.kycDocument2,
      orElse: () => GetOwnershipProofModel(),
    )
        : GetOwnershipProofModel();

    kycDoc3Value = (data.kycDocument3 ?? "").isNotEmpty
        ? listOfKycDoc.firstWhere(
          (e) => e.key == data.kycDocument3,
      orElse: () => GetKycDocModel(),
    )
        : GetKycDocModel();

    existingCookingFuelValue = (data.existingCookingFuel ?? "").isNotEmpty
        ? listOfCookingFuel.firstWhere(
          (e) => e.key == data.existingCookingFuel,
      orElse: () => GetExistingCookingFuelModel(),
    )
        : GetExistingCookingFuelModel();

    residentStatusValue = (data.residentStatus ?? "").isNotEmpty
        ? listOfResidentStatus.firstWhere(
          (e) => e.key == data.residentStatus,
      orElse: () => GetResidentStatusModel(),
    )
        : GetResidentStatusModel();

    chargeAreaValue = data.chargeArea != null
        ? listOfChargeArea.firstWhere(
          (e) => e.gid == data.chargeArea,
      orElse: () => GetChargeAreaListModel(),
    )
        : GetChargeAreaListModel();

    if (AppConfig.instanceInit()!.client == Client.purvaBharti ||
        AppConfig.instanceInit()!.client == Client.hngpl) {
      premiseTypeValue = data.premiseType != null
          ? listOfPremiseType.firstWhere(
            (e) => e.key == data.premiseType,
        orElse: () => GetPremiseTypeModel(),
      )
          : GetPremiseTypeModel();
    } else if (AppConfig.instanceInit()!.client == Client.hpoil) {
      premiseTypeController.text = data.premiseType ?? "";
    }

    listOfAllArea = [];
    if (data.chargeArea != null) {
      final List<GetAllAreaModel> areaList =
          HiveDataBase.allAreaBox?.values.toSet().toList() ?? [];
      listOfAllArea = areaList
          .where((e) => chargeAreaValue.gid == e.chargeAreaId)
          .toList();
    }
    areaValue = data.areaId != null
        ? listOfAllArea.firstWhere(
          (e) => e.gid == data.areaId,
      orElse: () => GetAllAreaModel(),
    )
        : GetAllAreaModel();

    firstController.text = data.firstName ?? "";
    middleController.text = data.middleName ?? "";
    lastController.text = data.lastName ?? "";
    // Older records hold typed text here, so only an existing file counts.
    final savedAgreementCopy = File(data.agreementCopy ?? "");
    agreementCopyPath =
    savedAgreementCopy.existsSync() ? savedAgreementCopy : File("");
    agreementDateController.text = data.agreementDate ?? "";
    guardianNameController.text = data.guardianName ?? "";
    emailIdController.text = data.emailId ?? "";
    buildingNumberController.text = data.buildingNumber ?? "";
    houseNumberController.text = data.houseNumber ?? "";
    colonyController.text = data.colonySocietyApartment ?? "";
    streetController.text = data.streetName ?? "";
    townController.text = data.town ?? "";
    pinCodeController.text = data.pinCode ?? "";
    numberKitchenController.text = data.noOfKitchen ?? "";
    numberBathroomController.text = data.noOfBathroom ?? "";
    familyMemberController.text = data.noOfFamilyMembers ?? "";
    nearestLandmarkController.text = data.nearestLandmark ?? "";
    kyc1NumberController.text = data.kycDocument1Number ?? "";
    kyc2NumberController.text = data.kycDocument2Number ?? "";
    kyc3NumberController.text = data.kycDocument3Number ?? "";
    custBankAccNumberController.text = data.bankAccountNumber ?? "";
    custIfscCodeController.text = data.bankIfscCode ?? "";
    custBankAddController.text = data.bankAddress ?? "";
    schemeAmountController.text = data.schemeTypeAmount ?? "";
    latController.text = data.latitude ?? "";
    longController.text = data.longitude ?? "";
    chequeNoController.text = data.chequeNumber ?? "";
    chequeDateController.text = data.chequeDepositDate ?? "";
    chequeAccountNoController.text = data.chequeBankAccount ?? "";
    chequeMicrNoController.text = data.chequeMicrAccount ?? "";
    mobileController.text = data.mobileNumber ?? "";
    altMobileController.text = data.alternateMobile ?? "";
    reasonRegistrationController.text = data.reasonRegistration ?? "";
    dobController.text = data.dob ?? "";
    doorNumberController.text = data.doorNumber ?? "";
    floorNumberController.text = data.floorNumber ?? "";
    wardNumberController.text = data.wardNumber ?? "";

    // Saved Aadhaar opens masked: **** **** 1234
    isAadhaar = isAadhaarSelected && kyc1NumberController.text.trim().isNotEmpty;

    idFrontPath = File(data.idFrontPath1 ?? "");
    idBackPath = File(data.idBackPath1 ?? "");
    addFrontPath = File(data.addFrontPath2 ?? "");
    addBackPath = File(data.addBackPath2 ?? "");
    nocDocPath = File(data.nocFrontPath3 ?? "");
    nocFrontPath = File(data.nocFrontPath3 ?? "");
    nocBackPath = File(data.nocBackPath3 ?? "");
    uploadCustomerPath = File(data.uploadCustomerPhoto ?? "");
    uploadHousePath = File(data.uploadHousePhoto ?? "");
    customerConsentPath = File(data.customerConsentPhoto ?? "");
    ownerConsentPath = File(data.ownerConsent ?? "");
    cancelChequePath = File(data.canceledChequePhoto ?? "");
    chequePath = File(data.chequePhoto ?? "");
    custBankNameValue = data.bankNameOfBank ?? "";
    paymentBankNameValue = data.payementBankName ?? "";
  }

  /// Kept for backward compatibility if any other screen still fires it.
  /// The registration page itself now passes the record via the page-load event.
  _updateLocalDataEvent(UpdateLocalDataEvent event, emit) async {
    try {
      isUpdate = event.isUpdate;
      index = event.index;
      localData = event.updatedModel;
      editingClientRequestId = event.updatedModel.clientRequestId;
      RegistrationSyncService.instance.pausedRequestId = editingClientRequestId;
      if (event.isUpdate) _populateFromLocal(localData);
    } catch (e) {
      log("_updateLocalDataEvent Error --> ${e.toString()}");
    }
    _eventCompleted(emit);
  }

  // ---------------------------------------------------------------------------
  // DROPDOWN / VALUE SETTERS
  // ---------------------------------------------------------------------------

  _setInterestValue(RegistrationFormSetInterestValue event, emit) {
    registrationTypeValue = event.registrationTypeValue;
    _eventCompleted(emit);
  }

  _setConversionPolicyValue(
      RegistrationFormSetConversionPolicyValue event, emit) {
    conversionPolicyValue = event.conversionPolicyValue;
    _eventCompleted(emit);
  }

  _setExtraFittingValue(RegistrationFormSetExtraFittingValue event, emit) {
    extraFittingValue = event.extraFittingValue;
    _eventCompleted(emit);
  }

  _setSocietyAllowValue(RegistrationFormSetSocietyAllowValue event, emit) {
    societyAllowValue = event.societyAllowValue;
    _eventCompleted(emit);
  }

  _setChargeAreaValue(RegistrationFormSetChargeAreaValue event, emit) {
    chargeAreaValue = event.chargeAreaValue;
    areaValue = GetAllAreaModel();
    listOfAllArea = [];
    if (chargeAreaValue.gid != null) {
      final List<GetAllAreaModel> dataList =
          HiveDataBase.allAreaBox?.values.toSet().toList() ?? [];
      listOfAllArea = dataList
          .where((element) => chargeAreaValue.gid == element.chargeAreaId)
          .toList();
    }
    _eventCompleted(emit);
  }

  _setAreaValue(RegistrationFormSetAreaValue event, emit) {
    areaValue = event.areaValue;
    _eventCompleted(emit);
  }

  _setGuardianTypeValue(RegistrationFormSetGuardianTypeValue event, emit) {
    guardianTypeValue = event.guardianTypeValue;
    _eventCompleted(emit);
  }

  _setPropertyCategoryValue(
      RegistrationFormSetPropertyCategoryValue event, emit) {
    propertyCategoryValue = event.propertyCategoryValue;
    listOfDepositOffline = [];
    schemeTypeValue = GetAllDepositOfflineModel();
    schemeAmountController.clear();
    if (propertyCategoryValue.id != null) {
      final List<GetAllDepositOfflineModel> dataList =
          HiveDataBase.allDepositOfflineBox?.values.toSet().toList() ?? [];
      listOfDepositOffline = dataList
          .where((e) => propertyCategoryValue.id == e.propertyCategoryId)
          .toList();
    }
    _eventCompleted(emit);
  }

  _setPropertyClassValue(RegistrationFormSetPropertyClassValue event, emit) {
    propertyClassValue = event.propertyClassValue;
    _eventCompleted(emit);
  }

  _setDistrictValue(RegistrationFormSetDistrictValue event, emit) {
    allDistrictValue = event.allDistrictValue;
    _eventCompleted(emit);
  }

  _setResidentStatusValue(RegistrationFormSetResidentStatusValue event, emit) {
    residentStatusValue = event.residentStatusValue;
    _eventCompleted(emit);
  }

  _setExistingCookingFuelValue(
      RegistrationFormSetExistingCookingFuelValue event, emit) {
    existingCookingFuelValue = event.existingCookingFuelValue;
    _eventCompleted(emit);
  }

  _setKycDoc1Value(RegistrationFormSetKycDoc1Value event, emit) {
    final previousKey = identityProofValue.key;
    identityProofValue = event.identityProofValue;

    // ID proof type changed: the old number belongs to a different document.
    if (previousKey != identityProofValue.key) {
      kyc1NumberController.clear();
      kyc1MaskedController.clear();
      isAadhaar = false;
    }

    log("identityProofValue-- ${identityProofValue.value}");
    _eventCompleted(emit);
  }

  _setKycDoc2Value(RegistrationFormSetKycDoc2Value event, emit) {
    kycDoc2Value = event.kycDoc2Value;
    _eventCompleted(emit);
  }

  _setKycDoc3Value(RegistrationFormSetKycDoc3Value event, emit) {
    kycDoc3Value = event.kycDoc3Value;
    _eventCompleted(emit);
  }

  _setPreferredBillValue(RegistrationFormSetPreferredBillValue event, emit) {
    preferredBillValue = event.preferredBillValue;
    _eventCompleted(emit);
  }

  _setCustBankNameValue(RegistrationFormSetCustBankNameValue event, emit) {
    custBankNameValue = event.custBankNameValue;
    _eventCompleted(emit);
  }

  _setPaymentBankNameValue(
      RegistrationFormSetPaymentBankNameValue event, emit) {
    paymentBankNameValue = event.paymentBankNameValue;
    _eventCompleted(emit);
  }

  _setInitialDepositStatusValue(
      RegistrationFormSetInitialDepositStatusValue event, emit) {
    initialDepositStatusValue = event.initialDepositStatusValue;
    _eventCompleted(emit);
  }

  _setSchemeTypeValue(RegistrationFormSchemeTypeValue event, emit) {
    schemeAmountController.text = "";
    schemeTypeValue = event.schemeTypeValue;
    if (schemeTypeValue.depositTypesId != null) {
      schemeAmountController.text =
          schemeTypeValue.firstDepositAmountWith.toString();
    }
    _eventCompleted(emit);
  }

  _selectSchemeTypeDetail(SchemeTypeDetailEvent event, emit) {
    if (schemeTypeValue.depositTypesId == null) {
      return Utils.errorSnackBar(
        msg: "The New Scheme Type field is requirement",
        context: event.context,
      );
    }
    return showDialog(
      context: event.context,
      builder: (BuildContext context) =>
          DepositPop(schemeTypeValue: schemeTypeValue),
    );
  }

  _setModeDepositValue(RegistrationFormSetModeDepositValue event, emit) {
    modeDepositValue = event.modeDepositValue;
    _eventCompleted(emit);
  }

  // ---------------------------------------------------------------------------
  // PHOTO PICKERS
  // ---------------------------------------------------------------------------

  Future<File?> _camera(BuildContext context) async {
    final photo = await MediaPickerHelper.cameraCapture(context: context);
    log("photo-->$photo");
    return photo;
  }

  Future<File?> _gallery(BuildContext context) async {
    final photo = await MediaPickerHelper.galleryCapture(context: context);
    log("photo-->$photo");
    return photo;
  }

  _selectIdFrontCameraCapture(SelectIdFrontCameraCapture event, emit) async {
    final p = await _camera(event.context);
    if (p != null) idFrontPath = p;
    _eventCompleted(emit);
  }

  _selectIdFrontGalleryCapture(SelectIdFrontGalleryCapture event, emit) async {
    final p = await _gallery(event.context);
    if (p != null) idFrontPath = p;
    _eventCompleted(emit);
  }

  _selectIdBackCameraCapture(SelectIdBackCameraCapture event, emit) async {
    final p = await _camera(event.context);
    if (p != null) idBackPath = p;
    _eventCompleted(emit);
  }

  _selectIdBackGalleryCapture(SelectIdBackGalleryCapture event, emit) async {
    final p = await _gallery(event.context);
    if (p != null) idBackPath = p;
    _eventCompleted(emit);
  }

  _selectAddFrontCameraCapture(SelectAddFrontCameraCapture event, emit) async {
    final p = await _camera(event.context);
    if (p != null) addFrontPath = p;
    _eventCompleted(emit);
  }

  _selectAddFrontGalleryCapture(
      SelectAddFrontGalleryCapture event, emit) async {
    final p = await _gallery(event.context);
    if (p != null) addFrontPath = p;
    _eventCompleted(emit);
  }

  _selectAddBackCameraCapture(SelectAddBackCameraCapture event, emit) async {
    final p = await _camera(event.context);
    if (p != null) addBackPath = p;
    _eventCompleted(emit);
  }

  _selectAddBackGalleryCapture(SelectAddBackGalleryCapture event, emit) async {
    final p = await _gallery(event.context);
    if (p != null) addBackPath = p;
    _eventCompleted(emit);
  }

  _selectNocDocCameraCapture(SelectNocDocCameraCapture event, emit) async {
    final p = await _camera(event.context);
    if (p != null) nocDocPath = p;
    _eventCompleted(emit);
  }

  _selectNocDocBackGalleryCapture(
      SelectNocDocBackGalleryCapture event, emit) async {
    final p = await _gallery(event.context);
    if (p != null) nocDocPath = p;
    _eventCompleted(emit);
  }

  _selectCustomerCameraCapture(SelectCustomerCameraCapture event, emit) async {
    final p = await _camera(event.context);
    if (p != null) uploadCustomerPath = p;
    _eventCompleted(emit);
  }

  _selectCustomerGalleryCapture(
      SelectCustomerGalleryCapture event, emit) async {
    final p = await _gallery(event.context);
    if (p != null) uploadCustomerPath = p;
    _eventCompleted(emit);
  }

  _selectHouseCameraCapture(SelectHouseCameraCapture event, emit) async {
    final p = await _camera(event.context);
    if (p != null) uploadHousePath = p;
    _eventCompleted(emit);
  }

  _selectHouseGalleryCapture(SelectHouseGalleryCapture event, emit) async {
    final p = await _gallery(event.context);
    if (p != null) uploadHousePath = p;
    _eventCompleted(emit);
  }

  _selectChqCameraCapture(SelectChqCameraCapture event, emit) async {
    final p = await _camera(event.context);
    if (p != null) chequePath = p;
    _eventCompleted(emit);
  }

  _selectChqGalleryCapture(SelectChqGalleryCapture event, emit) async {
    final p = await _gallery(event.context);
    if (p != null) chequePath = p;
    _eventCompleted(emit);
  }

  _selectAgreementCopyCameraCapture(
      SelectAgreementCopyCameraCapture event, emit) async {
    final p = await _camera(event.context);
    if (p != null) agreementCopyPath = p;
    _eventCompleted(emit);
  }

  _selectAgreementCopyGalleryCapture(
      SelectAgreementCopyGalleryCapture event, emit) async {
    final p = await _gallery(event.context);
    if (p != null) agreementCopyPath = p;
    _eventCompleted(emit);
  }

  _selectAgreementCopyFile(SelectAgreementCopyFile event, emit) async {
    final p = await MediaPickerHelper.documentPicker(context: event.context);
    if (p != null) agreementCopyPath = p;
    _eventCompleted(emit);
  }

  // ---------------------------------------------------------------------------
  // LOCATION / DATES
  // ---------------------------------------------------------------------------

  _btnLocation(RegistrationFormSetLocation event, emit) async {
    isLocationLoader = true;
    _eventCompleted(emit);
    await _setLocation(context: event.context);
    isLocationLoader = false;
    _eventCompleted(emit);
  }

  _setLocation({required BuildContext context}) async {
    var status = await Permission.location.status;
    if (status.isDenied) {
      status = await Permission.location.request();
    }
    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }

    if (await Permission.location.isGranted) {
      final getLocation = await DashboardHelper.getCurrentLocation();
      latController.text = getLocation?.latitude.toString() ?? "";
      longController.text = getLocation?.longitude.toString() ?? "";
      return getLocation;
    } else {
      Utils.errorSnackBar(msg: "Location permission denied", context: context);
    }
  }

  _setChequeDate(RegistrationFormSetChequeDateEvent event, emit) async {
    final DateTime? dateTime = await showDatePicker(
      context: event.context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (dateTime != null) {
      chequeDateController.text = DateFormat('dd-MM-yyyy').format(dateTime);
      _eventCompleted(emit);
    }
  }

  _selectDate(RegistrationFormSelectDateEvent event, emit) async {
    if (AppConfig.instanceInit()!.client == Client.hngpl || AppConfig.instanceInit()!.client == Client.purvaBharti) {
      final DateTime now = DateTime.now();
      // Latest allowed birth date: exactly 18 years ago today
      final DateTime maxDob = DateTime(now.year - 18, now.month, now.day);

      final DateTime? pickedDate = await showDatePicker(
        context: event.context,
        initialDate: maxDob,
        firstDate: DateTime(1900),
        lastDate: maxDob,
        helpText: 'Select Date of Birth',
      );

      if (pickedDate != null) {
        if (_calculateAge(pickedDate) < 18) {
          ScaffoldMessenger.of(event.context).showSnackBar(
            const SnackBar(content: Text('You must be at least 18 years old')),
          );
          return;
        }
        dobController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
        _eventCompleted(emit);
      } else if (kDebugMode) {
        print("Date is not selected");
      }
    } else {
      final DateTime? pickedDate = await showDatePicker(
        context: event.context,
        initialDate: DateTime.now(),
        firstDate: DateTime(1880),
        lastDate: DateTime(2780),
      );

      if (pickedDate != null) {
        dobController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
        _eventCompleted(emit);
      } else if (kDebugMode) {
        print("Date is not selected");
      }
    }
  }
  _selectAgreementDate(RegistrationFormSelectAgreementDateEvent event, emit) async {
    final DateTime? pickedDate = await showDatePicker(
        context: event.context,
        initialDate: DateTime.now(),
        firstDate: DateTime(1880),
        lastDate: DateTime(2780),
      );

      if (pickedDate != null) {
        agreementDateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
        _eventCompleted(emit);
      } else if (kDebugMode) {
        print("Date is not selected");
      }
  }

  int _calculateAge(DateTime birthDate) {
    final DateTime today = DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  _premiseType(RegistrationFormSetPremiseTypeValue event, emit) {
    premiseTypeValue = event.premiseTypeValue;
    _eventCompleted(emit);
  }

  /// Eye icon: toggles between masked (**** **** 1234) and visible.
  _isAadhaar(RegistrationFormIsAadhaarEvent event, emit) {
    isAadhaar = !isAadhaar;
    kyc1MaskedController.text = maskAadhaar(kyc1NumberController.text);
    _eventCompleted(emit);
  }

  // ---------------------------------------------------------------------------
  // VALIDATION + PREVIEW
  // ---------------------------------------------------------------------------

  bool get _isAgreementRequired => RegistrationFormHelper.isAgreementRequired(
    registrationType: registrationTypeValue.key ?? "",
    propertyCategoryName: propertyCategoryValue.name ?? "",
  );

  Future _performFieldValidation(RegistrationFormPreviewPageEvent event) async {
    final bool agreementRequired = _isAgreementRequired;
    return await RegistrationFormHelper.textFieldValidationCheck(
      context: event.context,
      registrationType: registrationTypeValue.key ?? "",
      reasonRegistration: reasonRegistrationController.text.trim(),
      chargeId: chargeAreaValue.gid ?? "",
      areaId: areaValue.gid ?? "",
      mobileNumber: mobileController.text.trim(),
      altMobileNo: altMobileController.text.trim(),
      firstName: firstController.text.trim(),
      middleName: middleController.text.trim(),
      lastName: lastController.text.trim(),
      // Blank when the fields are hidden, so stale input is not saved.
      agreementCopy: agreementRequired ? agreementCopyPath : File(""),
      agreementDate:
      agreementRequired ? agreementDateController.text.trim() : "",
      isAgreementRequired: agreementRequired,
      guardianType: guardianTypeValue.key ?? "",
      guardianName: guardianNameController.text.trim(),
      emailId: emailIdController.text.trim(),
      propertyCategoryId: propertyCategoryValue.id ?? "",
      propertyClassId: propertyClassValue.id ?? "",
      buildingNumber: buildingNumberController.text.trim(),
      houseNumber: houseNumberController.text.trim(),
      colonySocietyApartment: colonyController.text.trim(),
      streetName: streetController.text.trim(),
      town: townController.text.trim(),
      districtId: allDistrictValue.id ?? "",
      pinCode: pinCodeController.text.trim(),
      noOfKitchen: numberKitchenController.text.trim(),
      noOfBathroom: numberBathroomController.text.trim(),
      existingCookingFuel: existingCookingFuelValue.key ?? "",
      noOfFamilyMembers: familyMemberController.text.trim(),
      latitude: latController.text.trim(),
      longitude: longController.text.trim(),
      nearestLandmark: nearestLandmarkController.text.trim(),
      idProof: identityProofValue.key ?? "",
      // Always the REAL number, never kyc1MaskedController.
      idProofNo: kyc1NumberController.text.trim(),
      idFrontPath: idFrontPath.path.isEmpty ? File("") : idFrontPath,
      idBackPath: idBackPath.path.isEmpty ? File("") : idBackPath,
      addProof: kycDoc2Value.key ?? "",
      addProofNo: kyc2NumberController.text.trim(),
      addFrontPath: addFrontPath.path.isEmpty ? File("") : addFrontPath,
      addBackPath: addBackPath.path.isEmpty ? File("") : addBackPath,
      ownershipProperty: kycDoc3Value.key ?? "",
      ownerConsent: ownerConsentPath.path.isEmpty ? File("") : ownerConsentPath,
      housePath: uploadHousePath.path.isEmpty ? File("") : uploadHousePath,
      customerPath:
      uploadCustomerPath.path.isEmpty ? File("") : uploadCustomerPath,
      nocDocPath: nocDocPath.path.isEmpty ? File("") : nocDocPath,
      acceptConversionPolicy: conversionPolicyValue.key ?? "",
      acceptExtraFittingCost: extraFittingValue.key ?? "",
      societyAllowedMdpe: societyAllowValue.key ?? "",
      depositStatus: initialDepositStatusValue.key ?? "",
      reasonDeposit: reasonDepositStsController.text.trim(),
      schemeType: schemeTypeValue.depositTypesId ?? "",
      depositAmt: schemeAmountController.text.trim(),
      modeDepositValue: modeDepositValue.key ?? "",
      chqNo: chequeNoController.text.trim(),
      chqDate: chequeDateController.text.trim(),
      chqBank: paymentBankNameValue.toString(),
      chequeAccountNo: chequeAccountNoController.text.trim(),
      chequeMICRNo: chequeMicrNoController.text.trim(),
      chequePath: chequePath.path.isEmpty ? File("") : chequePath,
      canceledCheque: canceledCheque.path.isEmpty ? File("") : canceledCheque,
      bankAccountNumber: custBankAccNumberController.text.trim(),
      bankAddress: custBankAddController.text.trim(),
      bankIfscCode: custIfscCodeController.text.trim(),
      // FIX: was custBankAccNumberController (account number sent as bank name).
      bankNameOfBank: custBankNameValue,
      customerConsent:
      customerConsent.path.isEmpty ? File("") : customerConsent,
      eBillingModel: preferredBillValue.key ?? "",
      residentStatus: residentStatusValue.key ?? "",
      doorNumber: doorNumberController.text.toString(),
      dob: dobController.text.toString(),
      floorNumber: floorNumberController.text.toString(),
      premiseType: AppConfig.instanceInit()!.client == Client.hpoil
          ? premiseTypeController.text.toString()
          : premiseTypeValue.key ?? "",
      wardNumber: wardNumberController.text.toString(),
      // Tells the helper this is an edit, so it must NOT run the
      // "clientRequestId already exists" check or create a new id.
      isUpdate: isUpdate,
      clientRequestId: editingClientRequestId,

    );
  }

  _previewPage(RegistrationFormPreviewPageEvent event, emit) async {
    try {
      final validationResult = await _performFieldValidation(event);
      if (validationResult == null) return;
      isPreviewLoader = true;
      _eventCompleted(emit);
      localData = validationResult;

      // Editing: keep the SAME clientRequestId that was created when the
      // record was first saved, so the Hive copy is overwritten, not duplicated.
      if (isUpdate && editingClientRequestId != null) {
        localData.clientRequestId = editingClientRequestId;
      }

      log("saveCusRegData==>$localData");
      await _showPreviewDialog(event.context);
    } catch (e) {
      log("previewCheck-->${e.toString()}");
    }
    isPreviewLoader = false;
    _eventCompleted(emit);
  }

  Future<void> _showPreviewDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(50),
            child: AppBarWidget(boolLeading: true, title: "Customer Detail"),
          ),
          body: Container(
            color: AppColor.white,
            child: Stack(
              children: [
                SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _buildPreviewItems(context: context),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 8,
                  right: 8,
                  child: _buildBottomActions(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildPreviewItems({required BuildContext context}) {
    final client = AppConfig.instanceInit()!.client;
    final bool isFuture = registrationTypeValue.value == "Future Registration";

    return [
      _buildPopItem(
        isRequired: true,
        label: AppString.registrationType,
        value: registrationTypeValue.value ?? "",
      ),
      if (registrationTypeValue.key == "0")
        PopWidget.itemBuilder(
          textName: AppString.reasonRegistration,
          textValue: reasonRegistrationController.text,
        ),
      _buildPopItem(
        isRequired: true,
        label: AppString.conversionPolicy,
        value: conversionPolicyValue.value ?? "",
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.fittingCost,
        value: extraFittingValue.value ?? "",
      ),
      if (registrationTypeValue.key == "1")
        _buildPopItem(
          isRequired: true,
          label: AppString.mdpeAllow,
          value: societyAllowValue.value ?? "",
        ),
      _buildPopItem(
        isRequired: true,
        label: AppString.chargeArea,
        value: chargeAreaValue.chargeAreaName ?? "",
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.area,
        value: areaValue.areaName ?? "",
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.mobileNo,
        value: mobileController.text,
      ),
      _buildPopItem(
        label: AppString.alternateMobileNo,
        value: altMobileController.text,
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.firstName,
        value: firstController.text,
      ),
      _buildPopItem(label: AppString.middleName, value: middleController.text),
      _buildPopItem(
        isRequired: true,
        label: AppString.lastName,
        value: lastController.text,
      ),
      if (client == Client.purvaBharti ||
          client == Client.hpoil ||
          client == Client.hngpl)
        _buildPopItem(label: AppString.dob, value: dobController.text),
      PopWidget.itemBuilder(
        isRequired: !isFuture,
        textName: AppString.guardianType,
        textValue: guardianTypeValue.key == null
            ? ""
            : (guardianTypeValue.value ?? ""),
      ),
      PopWidget.itemBuilder(
        isRequired: !isFuture,
        textName: AppString.guardianName,
        textValue: guardianNameController.text,
      ),
      _buildPopItem(
        label: AppString.emailAddress,
        value: emailIdController.text,
      ),
      if (client == Client.purvaBharti ||
          client == Client.hpoil ||
          client == Client.hngpl) ...[
        _buildPopItem(
          label: AppString.doorNumber,
          value: doorNumberController.text,
        ),
        _buildPopItem(
          label: AppString.floorNumber,
          value: floorNumberController.text,
        ),
        _buildPopItem(
          label: AppString.wardNumber,
          value: wardNumberController.text,
        ),
      ],
      if (registrationTypeValue.key == "1") ...[
        _buildPopItem(
          isRequired: true,
          label: AppString.propertyCategory,
          value: propertyCategoryValue.name ?? "",
        ),
        _buildPopItem(
          isRequired: true,
          label: AppString.propertyClass,
          value: propertyClassValue.name ?? "",
        ),
        if (_isAgreementRequired) ...[
          _previewPhoto(
            isRequired: true,
            title: AppString.agreementCopy,
            file: agreementCopyPath,
          ),
          PopWidget.divider(),
          _buildPopItem(
            isRequired: true,
            label: AppString.agreementDate,
            value: agreementDateController.text,
          ),
        ],
      ],
      _buildPopItem(
        isRequired: true,
        label: AppString.buildingNumber,
        value: buildingNumberController.text,
      ),
      if (client == Client.purvaBharti || client == Client.hngpl)
        PopWidget.itemBuilder(
          isRequired: true,
          textName: AppString.premiseType,
          textValue: premiseTypeValue.key == null
              ? ""
              : (premiseTypeValue.value ?? ""),
        )
      else if (client == Client.hpoil)
        _buildPopItem(
          isRequired: true,
          label: AppString.premiseType,
          value: premiseTypeController.text,
        ),
      _buildPopItem(
        isRequired: true,
        label: AppString.houseNumber,
        value: houseNumberController.text,
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.colony,
        value: colonyController.text,
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.streetName,
        value: streetController.text,
      ),
      _buildPopItem(label: AppString.town, value: townController.text),
      _buildPopItem(
        isRequired: true,
        label: AppString.district,
        value: allDistrictValue.districtName ?? "",
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.pinCode,
        value: pinCodeController.text,
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.noOfKitchen,
        value: numberKitchenController.text,
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.noOfBathroom,
        value: numberBathroomController.text,
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.fuel,
        value: existingCookingFuelValue.value ?? "",
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.noOfFamilyMembers,
        value: familyMemberController.text,
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.locationLat,
        value: latController.text,
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.locationLong,
        value: longController.text,
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.idProof,
        value: identityProofValue.value ?? "",
      ),
      _buildPopItem(
        isRequired: true,
        label: AppString.idProofNo,
        // Aadhaar is always shown masked in the preview.
        value: isAadhaarSelected
            ? maskAadhaar(kyc1NumberController.text)
            : kyc1NumberController.text,
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: _previewPhoto(
              isRequired: true,
              title: AppString.idProofFront,
              file: idFrontPath.path.isEmpty ? File("") : File(idFrontPath.path),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: _previewPhoto(
              title: AppString.idProofBack,
              file: idBackPath.path.isEmpty ? File("") : File(idBackPath.path),
            ),
          ),
        ],
      ),
      PopWidget.divider(),
      PopWidget.itemBuilder(
        isRequired: !isFuture,
        textName: AppString.addProof,
        textValue: (kycDoc2Value.key ?? "").isEmpty
            ? "-"
            : (kycDoc2Value.value ?? "-"),
      ),
      PopWidget.itemBuilder(
        isRequired: !isFuture,
        textName: AppString.addProofNo,
        textValue: kyc2NumberController.text,
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: _previewPhoto(
              isRequired: !isFuture,
              title: AppString.addProofFront,
              file:
              addFrontPath.path.isEmpty ? File("") : File(addFrontPath.path),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: _previewPhoto(
              title: AppString.addProofBack,
              file: addBackPath.path.isEmpty ? File("") : File(addBackPath.path),
            ),
          ),
        ],
      ),
      PopWidget.divider(),
      if (registrationTypeValue.key != "0") ...[
        PopWidget.itemBuilder(
          textName: AppString.ownershipProperty,
          textValue:
          kycDoc3Value.key == null ? "-" : (kycDoc3Value.value ?? "-"),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: _previewPhoto(
                title: AppString.customerImg,
                file: uploadCustomerPath.path.isEmpty
                    ? File("")
                    : File(uploadCustomerPath.path),
              ),
            ),
            const SizedBox(width: 8),
            if (kycDoc3Value.value == "Rented") ...[
              Flexible(
                child: _previewPhoto(
                  isRequired: true,
                  title: AppString.nocDoc,
                  file:
                  nocDocPath.path.isEmpty ? File("") : File(nocDocPath.path),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: _previewPhoto(
                title: AppString.houseImg,
                file: uploadHousePath.path.isEmpty
                    ? File("")
                    : File(uploadHousePath.path),
              ),
            ),
          ],
        ),
        PopWidget.divider(),
        PopWidget.itemBuilder(
          isRequired: true,
          textName: AppString.initDepositStatus,
          textValue: initialDepositStatusValue.key == null
              ? "-"
              : (initialDepositStatusValue.value ?? "-"),
        ),
        PopWidget.itemBuilder(
          isRequired: true,
          textName: AppString.schemeType,
          textValue: schemeTypeValue.depositTypesId == null
              ? "-"
              : (schemeTypeValue.depositName ?? "-"),
        ),
        PopWidget.itemBuilder(
          isRequired: true,
          textName: AppString.schemeAmt,
          textValue: schemeAmountController.text.isEmpty
              ? "-"
              : schemeAmountController.text,
        ),
        PopWidget.itemBuilder(
          isRequired: true,
          textName: AppString.modeDeposit,
          textValue: modeDepositValue.key == null
              ? "-"
              : (modeDepositValue.value ?? "-"),
        ),
        if (modeDepositValue.key == "1") ...[
          PopWidget.itemBuilder(
            isRequired: true,
            textName: AppString.chqNo,
            textValue:
            chequeNoController.text.isEmpty ? "-" : chequeNoController.text,
          ),
          PopWidget.itemBuilder(
            isRequired: true,
            textName: AppString.chqDate,
            textValue: chequeDateController.text,
          ),
          PopWidget.itemBuilder(
            isRequired: true,
            textName: AppString.chqBank,
            textValue: paymentBankNameValue,
          ),
          PopWidget.itemBuilder(
            isRequired: true,
            textName: AppString.chequeAccountNo,
            textValue: chequeAccountNoController.text,
          ),
          PopWidget.itemBuilder(
            isRequired: true,
            textName: AppString.chequeMICRNo,
            textValue: chequeMicrNoController.text,
          ),
          _previewPhoto(
            isRequired: true,
            title: AppString.chqPhoto,
            file: chequePath.path.isEmpty ? File("") : File(chequePath.path),
          ),
        ],
      ],
      SizedBox(height: MediaQuery.of(context).size.height * 0.09),
    ];
  }

  Widget _buildPopItem({
    required String label,
    required String value,
    bool isRequired = false,
  }) {
    return PopWidget.itemBuilder(
      isRequired: isRequired,
      textName: label,
      textValue: value,
    );
  }

  Widget _buildBottomActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        isSaveLoader
            ? DottedLoaderWidget()
            : ButtonWidget(
          text: AppString.save,
          onPressed: () {
            BlocProvider.of<RegistrationFormBloc>(context)
                .add(RegistrationFormSaveLocalDataEvent(context: context));
          },
        ),
        ButtonWidget(
          text: AppString.edit,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  _saveLocalData(RegistrationFormSaveLocalDataEvent event, emit) async {
    if (isSaveLoader) return; // ignore double taps
    isSaveLoader = true;
    _eventCompleted(emit);

    // Editing must always carry the original id.
    if (isUpdate && editingClientRequestId != null) {
      localData.clientRequestId = editingClientRequestId;
    }

    bool completed = false;
    try {
      // Only direct-submit clients send on Save; others always queue in Hive.
      final sendNow = RegistrationSyncService.instance.isDirectSubmitClient &&
          await RegistrationSyncService.instance.hasInternet();

      if (sendNow) {
        try {
          final res = await ViewSyncRecordHelper.sendData(
            context: event.context,
            custRegSyncData: localData,
          );

          if (res != null) {
            // Now on the server: remove the queued Hive copy (by its id).
            if (isUpdate && editingClientRequestId != null) {
              await RegistrationFormHelper.deleteLocalRecord(
                editingClientRequestId,
              );
            }
            final ctx = AppNavigator.navigatorKey.currentContext;
            if (ctx != null) {
              Utils.successSnackBar(
                msg: res.message?.first.message ??
                    "Data sent to server successfully",
                context: ctx,
              );
            }
            completed = true;
          } else {
            // Server rejected the data (sendData already showed the error).
            // Keep the user on the form to correct it.
            isSaveLoader = false;
            _eventCompleted(emit);
            return;
          }
        } on SocketException catch (e) {
          log("Send failed (no connection), saving offline --> $e");
        } on TimeoutException catch (e) {
          log("Send timed out, saving offline --> $e");
        } on DioException catch (e) {
          final isNetworkError = e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.sendTimeout ||
              e.type == DioExceptionType.receiveTimeout;
          if (!isNetworkError) rethrow;
          log("Send failed (network), saving offline --> $e");
        }
      }
      if (!completed) {
        completed = await RegistrationFormHelper.addCustRegSyncLocalDB(
          context: event.context,
          custRegSyncStore: localData,
          isUpdate: isUpdate,
          index: index,
        );
      }
    } catch (e) {
      log("_saveLocalData Error --> ${e.toString()}");
      final ctx = AppNavigator.navigatorKey.currentContext;
      if (ctx != null) Utils.errorSnackBar(msg: e.toString(), context: ctx);
    }

    isSaveLoader = false;
    _eventCompleted(emit);

    if (completed) {
      editingClientRequestId = null;
      RegistrationSyncService.instance.pausedRequestId = null;
      AppNavigator.pushAndRemoveUntil(DashboardPage());
    }
  }
  _eventCompleted(Emitter<RegistrationFormState> emit) {
    kyc1MaskedController.text = maskAadhaar(kyc1NumberController.text);
    emit(
      RegistrationFormGetAllDataState(
        isPageLoader: isPageLoader,
        isLocationLoader: isLocationLoader,
        isUpdate: isUpdate,
        labelModel: getLabelModel,
        registrationTypeValue: registrationTypeValue,
        getNotInterestedList: listOfRegistrationType,
        conversionPolicyValue: conversionPolicyValue,
        conversionPolicyList: listOfConversionPolicy,
        extraFittingValue: extraFittingValue,
        extraFittingCostList: listOfExtraFittingCost,
        societyAllowValue: societyAllowValue,
        societyAllowList: listOfSocietyAllow,
        getNotInterestedModel: getNotInterestedModel,
        getAcceptConversionPolicyModel: getAcceptConversionPolicyModel,
        getAcceptExtraFittingCostModel: getAcceptExtraFittingCostModel,
        getSocietyAllowModel: getSocietyAllowModel,
        chargeAreaValue: chargeAreaValue,
        getChargeAreaListModel: listOfChargeArea,
        areaValue: areaValue,
        getAllAreaModel: listOfAllArea,
        guardianTypeValue: guardianTypeValue,
        getGuardianTypeList: listOfGuardianType,
        propertyCategoryValue: propertyCategoryValue,
        propertyClassValue: propertyClassValue,
        identityProofValue: identityProofValue,
        identityProofList: listOfIdentityProof,
        getIdentityProofModel: getIdentityProofModel,
        ownershipProofValue: kycDoc2Value,
        ownershipProofList: listOfOwnershipProof,
        getOwnershipProofModel: getOwnershipProofModel,
        kycDoc3Value: kycDoc3Value,
        kycDocList: listOfKycDoc,
        getKycDocModel: getKycDocModel,
        getGuardianTypeModel: getGuardianTypeModel,
        existingCookingFuelValue: existingCookingFuelValue,
        existingCookingFuelList: listOfCookingFuel,
        getExistingCookingFuelModel: getExistingCookingFuelModel,
        residentStatusValue: residentStatusValue,
        getResidentStatusList: listOfResidentStatus,
        getResidentStatusModel: getResidentStatusModel,
        getPropertyClassModel: listOfProClass,
        getPropertyCategoryModel: listOfProCategory,
        eBillingValue: preferredBillValue,
        eBillingList: listOfEBilling,
        getEBillingModel: getEBillingModel,
        initialDepositStatusValue: initialDepositStatusValue,
        initialDepositStatusList: listOfInitialDepositStatus,
        depositOfflineValue: schemeTypeValue,
        getAllDepositOfflineModel: getAllDepositOfflineModel,
        getAllDepositOfflineList: listOfDepositOffline,
        modeDepositValue: modeDepositValue,
        modeDepositList: listOfModeOfDeposit,
        getInitialDepositStatusModel: getInitialDepositStatusModel,
        getModeOfDepositModel: getModeOfDepositModel,
        reasonRegistrationController: reasonRegistrationController,
        mobileController: mobileController,
        altMobileController: altMobileController,
        firstController: firstController,
        middleController: middleController,
        lastController: lastController,
        agreementCopyPath: agreementCopyPath,
        agreementDateController: agreementDateController,
        guardianNameController: guardianNameController,
        emailIdController: emailIdController,
        buildingNumberController: buildingNumberController,
        houseNumberController: houseNumberController,
        colonyController: colonyController,
        streetController: streetController,
        townController: townController,
        pinCodeController: pinCodeController,
        numberKitchenController: numberKitchenController,
        numberBathroomController: numberBathroomController,
        familyMemberController: familyMemberController,
        nearestLandmarkController: nearestLandmarkController,
        kyc1NumberController: kyc1NumberController,
        kyc1MaskedController: kyc1MaskedController,
        kyc2NumberController: kyc2NumberController,
        kyc3NumberController: kyc3NumberController,
        custBankAccNumberController: custBankAccNumberController,
        custIfscCodeController: custIfscCodeController,
        custBankAddController: custBankAddController,
        reasonDepositStsController: reasonDepositStsController,
        schemeAmountController: schemeAmountController,
        allDistrictValue: allDistrictValue,
        getAllDistrictModel: listOfAllDistrict,
        latitudeController: latController,
        longitudeController: longController,
        chequeNoController: chequeNoController,
        chequeDateController: chequeDateController,
        chequeAccountNoController: chequeAccountNoController,
        chequeMicrNoController: chequeMicrNoController,
        custBankNameValue: custBankNameValue,
        paymentBankNameValue: paymentBankNameValue,
        custBankNameList: listOfCustBankName,
        paymentBankNameList: paymentBankNameList,
        idBackFilePath: idBackPath,
        idFrontFilePath: idFrontPath,
        eleBillFrontPath: addFrontPath,
        eleBillBackPath: addBackPath,
        nocDocPath: nocDocPath,
        nocFrontPath: nocFrontPath,
        nocBackPath: nocBackPath,
        uploadCustomerPath: uploadCustomerPath,
        uploadHousePath: uploadHousePath,
        customerConsentPath: customerConsentPath,
        ownerConsentPath: ownerConsentPath,
        cancelChequePath: cancelChequePath,
        chequePath: chequePath,
        isPreviewLoader: isPreviewLoader,
        isSaveLoader: isSaveLoader,
        dobController: dobController,
        doorNumberController: doorNumberController,
        floorNumberController: floorNumberController,
        wardNumberController: wardNumberController,
        listOfPremiseType: listOfPremiseType,
        premiseTypeValue: premiseTypeValue,
        premiseTypeController: premiseTypeController,
        isAadhaar: isAadhaar,
      ),
    );
  }

  Widget _previewPhoto({
    required String title,
    required File file,
    bool isRequired = false,
  }) {
    return PhotoUploadWidget(
      isRequired: isRequired,
      title: title,
      imagePath: file,
      onTap: () {},
    );
  }
}