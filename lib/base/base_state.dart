import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simple_connection_checker/simple_connection_checker.dart';

import '../commons.dart';
import '../constants/constants.dart';
import '../di/service_locator.dart';
import 'base_navigator.dart';
import 'base_view_model.dart';

abstract class BaseState<
  W extends StatefulWidget,
  VM extends BaseViewModel,
  N extends BaseNavigator
>
    extends State<W>
    implements BaseNavigator {
  final VM viewModel = serviceLocator<VM>();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  bool isOnline = false;
  Widget buildBody();

  N getNavigator();
  PreferredSize? buildAppBar() {
    return null;
  }

  // Widget? buildbottomNavBar() {
  //   return null;
  // }

  PageIdentifier getPageIdentifier();

  Widget? buildendDrawerScreen() {
    return null;
  }

  Color? setBackgroundColor() {
    return Colors.white;
  }

  // @override
  // void navigateToOnboarding() {
  //   navigateWithSlideTransitionAndRemoveUntil(
  //     context,
  //     OnboardingPageView(),
  //     (route) => false,
  //   );
  // }

  void showAccountSuspendedDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Colors.grey[50]!],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated Icon
              getAssetImage('suspendid.gif', height: 120),

              const SizedBox(height: 20),

              // Title
              Text(
                'Account Temporarily Suspended',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: HexColor.fromHex('redApple'),
                  letterSpacing: 0.5,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              // Subtitle
              Text(
                'We\'ve restricted access to your account. '
                'Please contact support to resolve this.',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey[700],
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              // Gradient Button
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  // _launchSupport(context); // Implement support contact
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: HexColor.fromHex('darkRoom'),
                  ),
                  child: Center(
                    child: Text(
                      'CONTACT SUPPORT NOW',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Secondary Option
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'I\'ll do it later',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void loadPageData({dynamic value});
  StreamSubscription? subscription;
  void postInitState() async {
    SimpleConnectionChecker _simpleConnectionChecker =
        SimpleConnectionChecker();
    if (mounted) {
      subscription = _simpleConnectionChecker.onConnectionChange.listen((
        connected,
      ) {
        setState(() {
          var prevVal = isOnline;
          if (prevVal != connected) {
            isOnline = connected;
            if (isOnline) {
              onNetworkConnected();
            }
          }
        });
      });
    }
  }

  Future<bool> provideOnWillPopScopeCallBack() async {
    return Future.value(true);
  }

  @override
  void initState() {
    viewModel.setNavigator(getNavigator());
    loadPageData();
    super.initState();
    postInitState();
  }

  @override
  void didChangeDependencies() async {
    context.dependOnInheritedWidgetOfExactType();
    if (mounted) {
      var temp = await SimpleConnectionChecker.isConnectedToInternet();
      if (temp != isOnline) {
        setState(() {
          isOnline = temp;
        });
      }
    }
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
    child: Scaffold(
      // bottomNavigationBar: buildbottomNavBar(),
      resizeToAvoidBottomInset: true,
      key: scaffoldKey,
      endDrawer: buildendDrawerScreen(),
      appBar: buildAppBar(),
      backgroundColor: setBackgroundColor() ?? HexColor.fromHex("#FBFBFB"),
      body: (!isOnline && getPageIdentifier() == PageIdentifier.notification)
          ? NointernetPage(
              showMessage: () {
                showMessage("Your internet connection is not stable");
              },
            )
          : ChangeNotifierProvider.value(
              value: viewModel,
              child: SafeArea(child: buildBody()),
            ),
    ),
  );

  void push({required Widget widget}) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(builder: (context) => widget),
          // PageRouteBuilder(
          //   transitionDuration: const Duration(milliseconds: 500),
          //   pageBuilder: (context, animation, secondaryAnimation) {
          //     return widget;
          //   },
          //   transitionsBuilder: (
          //     context,
          //     animation,
          //     secondaryAnimation,
          //     child,
          //   ) {
          //     var begin = const Offset(1.0, 0.0);
          //     var end = Offset.zero;
          //     var curve = Curves.ease;

          //     var tween = Tween(
          //       begin: begin,
          //       end: end,
          //     ).chain(CurveTween(curve: curve));

          //     var offsetAnimation = animation.drive(tween);

          //     return SlideTransition(position: offsetAnimation, child: child);
          //   },
          // ),
        )
        .then((value) => loadPageData(value: value));
  }

  // void pop({dynamic result}) {
  //   if (Navigator.canPop(context) && mounted) Navigator.of(context).pop();
  // }
  // HexColor.fromHex("#048193")
  Widget showProgressBar({bool? reduceSize}) {
    return Center(child: CircularProgressIndicator());
  }

  void navigateWithSlideTransition(BuildContext context, Widget destination) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, animation, secondaryAnimation) {
          return destination;
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          var begin = const Offset(1.0, 0.0);
          var end = Offset.zero;
          var curve = Curves.ease;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));

          var offsetAnimation = animation.drive(tween);

          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
    );
  }

  void navigateWithSlideTransitionAndRemoveUntil(
    BuildContext context,
    Widget destination,
    RoutePredicate? predicate,
  ) {
    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, animation, secondaryAnimation) {
          return destination;
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          var begin = const Offset(1.0, 0.0);
          var end = Offset.zero;
          var curve = Curves.ease;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));

          var offsetAnimation = animation.drive(tween);

          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
      (route) => false,
    );
  }

  void navigateWithSlideTransitionReplacement(
    BuildContext context,
    Widget destination,
  ) {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, animation, secondaryAnimation) {
          return destination;
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          var begin = const Offset(1.0, 0.0);
          var end = Offset.zero;
          var curve = Curves.ease;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));

          var offsetAnimation = animation.drive(tween);

          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
    );
  }

  @override
  void showNoInternetPage() {
    navigateWithSlideTransition(
      context,
      NointernetPage(
        showMessage: () {
          showMessage("Your internet connection is not stable");
        },
      ),
    );
  }

  @override
  void navigateToLogin() {
    // Navigator.pushAndRemoveUntil(
    //   context,
    //   MaterialPageRoute(builder: (context) => SignUpScreen()),
    //   (route) => false,
    // );
  }

  // void showTextMessage(String message){
  //   Text(message);
  // }
  @override
  void showMessage(String message) {
    if (mounted) {
      // Hide any existing SnackBars
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      String errorMessage = message.toString();

      // If the error message contains "Exception: ", remove that prefix
      if (errorMessage.contains("Exception: ")) {
        errorMessage = errorMessage.split("Exception: ")[1];
      }
      // Create a top-positioned modern notification
      final snackBar = SnackBar(
        content: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Wrap(
                  children: [
                    Text(
                      errorMessage,
                      style: TextStyle(fontSize: 14, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        backgroundColor: HexColor.fromHex('redApple'),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height - 300,
          left: 16,
          right: 16,
          top: 16,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 6,
      );

      // Show the notification
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }

  @override
  void showSuccessMessage(String message) {
    if (mounted) {
      // Hide any existing SnackBars
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      String errorMessage = message.toString();

      // If the error message contains "Exception: ", remove that prefix
      if (errorMessage.contains("Exception: ")) {
        errorMessage = errorMessage.split("Exception: ")[1];
      }
      // Create a top-positioned modern notification
      final snackBar = SnackBar(
        content: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Wrap(
                  children: [
                    Text(
                      errorMessage,
                      style: TextStyle(fontSize: 14, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        backgroundColor: HexColor.fromHex('naturalGreen'),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height - 300,
          left: 16,
          right: 16,
          top: 16,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 6,
      );

      // Show the notification
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }

  @override
  void showDonePopUp(String heading, String subHeading, dynamic callback) {
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (context) {
          return AlertDialog(
            backgroundColor: HexColor.fromHex('crystalWhite'),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // getSvgAssetImage('Done-TwoTone.svg'),
                SizedBox(height: 12),
                Text(
                  heading,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: CustomFontWeight.medium,
                    letterSpacing: 0.96,
                    color: HexColor.fromHex('darkRoom'),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  subHeading,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: CustomFontWeight.medium,
                    color: HexColor.fromHex('concrete'),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }
    Future.delayed(Duration(seconds: 2), () {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      if (callback != null) {
        callback();
      }
    });
  }

  void showMessageWithoutBorder(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).hideCurrentSnackBar(); //for solving multiple snackbar problem
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      //   ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      //     duration: const Duration(seconds: 2),
      //     backgroundColor: Theme.of(context).indicatorColor,
      //     content: Text(
      //       message,
      //       style: TextStyle(color: Theme.of(context).primaryColor),
      //     ),
      //   ));
      // }
      // Fluttertoast.cancel();
      // Fluttertoast.cancel();
      // Fluttertoast.showToast(
      //     msg: message,
      //     fontSize: 30,
      //     backgroundColor: Theme.of(context).indicatorColor,
      //     textColor: Theme.of(context).primaryColor,
      //     gravity: ToastGravity.CENTER);
      final snackBar = SnackBar(
        content: Wrap(
          children: [
            const Icon(Icons.error, size: 18, color: Colors.red),
            const SizedBox(width: 5),
            Text(
              message,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w400,
                color: Color.fromARGB(255, 250, 10, 10),
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 120, left: 20, right: 20),
        padding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        backgroundColor: Colors.white,
        duration: const Duration(seconds: 2),
      );

      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }

  @override
  void dispose() {
    subscription?.cancel();
    super.dispose();
  }

  void onNetworkConnected() {}
}

class NointernetPage extends StatelessWidget {
  final Function showMessage;
  const NointernetPage({super.key, required this.showMessage});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.white,
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.16),
              // getSvgAssetImage('wifi.svg',
              //     height: MediaQuery.of(context).size.height * 0.4),
              SizedBox(height: MediaQuery.of(context).size.height * 0.1),
              AlternateRichText(
                textOne: 'Oo',
                textTwo: 'ps',
                styleOne: TextStyle(
                  color: HexColor.fromHex('darkRoom'),
                  fontSize: 32,
                  fontWeight: CustomFontWeight.semiBold,
                ),
                styleTwo: TextStyle(
                  color: HexColor.fromHex('gold'),
                  fontSize: 32,
                  fontWeight: CustomFontWeight.semiBold,
                ),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.04),
              Text(
                'Check your internet connection',
                style: TextStyle(
                  color: HexColor.fromHex('concrete'),
                  fontSize: 15,
                  fontWeight: CustomFontWeight.medium,
                ),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.05),
              CustomButton(
                buttonText: 'TRY AGAIN',
                color: HexColor.fromHex('gold'),
                height: MediaQuery.of(context).size.height * 0.06,
                width: MediaQuery.of(context).size.width * 0.9,
                action: () {
                  // print("hhh");
                  // showMessage();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: HexColor.fromHex('darkRoom'),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                      content: Text(
                        'Your internet connection is not stable.Try again later',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  );
                },
              ),
              // MaterialButton(
              //   color: Theme.of(context).indicatorColor,
              //   onPressed: () {
              //     Navigator.of(context).pushAndRemoveUntil(
              //         MaterialPageRoute(
              //           builder: (context) => const Dashboard(),
              //         ),
              //         (route) => false);
              //   },
              //   child: const Text(
              //     "Try Again",
              //     style: TextStyle(
              //       color: Colors.white,
              //     ),
              //   ),
              // )
            ],
          ),
        ),
      ),
    );
  }
}
