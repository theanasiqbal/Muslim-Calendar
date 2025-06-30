abstract class BaseNavigator {
  void navigateToLogin();
  void showMessage(String message);
  void showSuccessMessage(String message);
  void showDonePopUp(String heading, String subHeading, dynamic callback);
  void pop();

  void showNoInternetPage();
  void showProfileUpdate();
  void navigateToDashboard();
  void refreshToken();
}
