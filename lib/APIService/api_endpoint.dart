class APIEndPoint {
  static String login = 'login';
  static String logout = 'logout';
  static String operatorDetails = 'OperatorDetails';
  static String changePassword = "ChangePassword";
  static String operatorRejected = "OperatorRejected";
  static String operatorSaveQr = "OperatorSaveQr";
  static String farmerSavedQrCode = "QrCodeByFarmerRegNo";
  static String getCropList = "cropmaster";
  static String deleteQrCode = "DeleteQRCodes/deleteqrcode";
  static String operatorSaveLocation = "operatorSaveLocation";
  static String dashboardData = "Dashboard";
  static String getUpdates = "GetUpdates";
  static String getProfile = "ProfileDetails";

  static String inchargeDetails = "InchargeDetails";
  static String machineDetails = "MachineDetails";
  static String uploadFarmerRemark = "UploadFarmerRemark";
  static String getFarmerRemark = "GetFarmerRemark";
  static String getDistrict = "DistrictMaster";
  static String getBlockMaster = "BlockMaster"; // added for block API
  static String getWareHouse = "WarehouseMaster";
  static String getWareHouseNew = "WarehouseMasterNew";
  static String dispatchToWareHouse = "DispatchedToWareHouse";
  static String rejectedInchargeDashboard = "Rejected_Incharge";
  static String sentInchargeDashboard = "Sent_Incharge_Dashboard";
  static String vehicleDetails = "vehicle_details";

  // WareHouse Detail
  static String wareHouseDetails = "WarehouseDetailsQrCodeWise";
  static String getItemByVehicleNo = "WarehouseDetailsVehicleWise";
  static String wareHouseAccepted = "WarehouseAcceptedRecords";
  static String wareHouseRejected = "WareHouseRejectedRecords";
  static String rejectedInWareHousePartially = "RejectedInWareHousePartially";
  static String receivedInWareHousePartially = "ReceivedInWareHousePartially";

  // Farmer Details
  static String farmerDetails = "farmerDetails";
  static String getYield = "Yield";
  static String updateWarehouseMaster = "UpdateWarehouseMaster";
  static String getWarehouseLatLongStatus = "GetWarehouseLatLongStatus";

  // PACS Detail
  static String updatePacsMaster = "UpdatePacsMaster";
  static String getPacsStatus = "GetPacsStatus";

  // Aadhaar Authentication (Mobile SDK Backend Proxy)
  static String aadhaarPrepareRequest = "Aadhaar/PrepareAuthRequest";
  static String aadhaarVerifyResponse = "Aadhaar/VerifySdkResponse";
}
