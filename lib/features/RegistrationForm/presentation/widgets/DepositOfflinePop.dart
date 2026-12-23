import 'package:flutter/material.dart';
import 'package:pbg_app/Utils/common_widgets/message_box_one_button_pop.dart';
import 'package:pbg_app/Utils/common_widgets/res/app_config.dart';
import 'package:pbg_app/Utils/common_widgets/res/enums.dart';
import 'package:pbg_app/features/Dashboard/domain/model/get_all_deposit_offline_model.dart';

class DepositPop extends StatelessWidget {
 final GetAllDepositOfflineModel schemeTypeValue;
  const DepositPop({super.key, required this.schemeTypeValue});

  @override
  Widget build(BuildContext context) {
    return MessageBoxOneButtonPopWidget(
      child: Column(
        children: [
          RowWidget(
              lText: AppConfig.instanceInit()!.client == Client.hngpl ? "Scheme Name" : "Deposit Name",
              rText: schemeTypeValue.depositName ?? ""
          ),
          RowWidget(
            lText: AppConfig.instanceInit()!.client == Client.hngpl ? "Registration Amount" : "Deposit Amount",
            rText: AppConfig.instanceInit()!.client == Client.hngpl ? schemeTypeValue.depositAmount.toString() : schemeTypeValue.firstDepositAmountWith.toString(),
          ),
          RowWidget(
              lText: "Scheme Month",
              rText: schemeTypeValue.schemeMonth.toString()
          ),
          RowWidget(
              lText: "Equipment Deposit Amount",
              rText: schemeTypeValue.equipmentDepositAmount.toString()
          ),
          RowWidget(
              lText: "GAS Amount",
              rText: schemeTypeValue.gasDepositAmount.toString()
          ),
          RowWidget(
            lText: "First Deposit Amount",
            rText: schemeTypeValue.firstDepositAmountWith.toString(),
          ),
        ],
      ),
    );
  }
}
