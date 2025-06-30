// enum Environment { staging, local }
//
// const mode = Environment.staging;
// const baseUrl = (mode == Environment.local)
//     ? "https://kind-asp-obviously.ngrok-free.app"
//     : "https://dev.bulliun.com";
enum PageIdentifier {
  //identifier used for page if conditioning if required
  enterPhoneNumber,
  otp,
  setPassword,
  enterPassword,
  forgotPassword,
  setPin,
  confirmPin,
  dashboard,
  splash,
  onboarding,
  login,
  signUp,
  profileUpdate,
  notification,
  transaction,
  pinVerification,
  securitySettingsPage,
  none,
  resetPin,
  resetPassword,
  userSettingLanguage,
  recharge,
  payBill,
  transactionDetail,
  rewardsPage,
  deleteAcknowledgement,
  createPaymentFlow,
  makePaymentFlow,
  cryptoKyc,
  bankKyc,
  buyGold,
  buyGoldcheckout,
  checkoutVerification,
  sellGold,
  sellGoldVerification,
  settings,
  changePin,
  withdrawGold,
}

const apiVersion =
    "v2"; //used everywhere where api is called in api url . this shows the version of api's that are currently used also if we need to change it in the future we we have to change it only here

enum PinResetIdentifier { currentPin, newPin, confirmNewPin }

enum FlowIdentifier {
  signup,
  login,
  forgotPassword,
  newDeviceEnrollment,
  initial,
}
