import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

extension HexColor on Color {
  static final Map<String, String> _namedColors = {
    "gold": "FFD700",
    "redApple": "FF5C5C",
    "green": "34B281",
    "naturalBlue": "2E8BF9",
    "darkRoom": "282F3E",
    "blackWhole": "484E5B",
    "concrete": "94979E",
    "silver": "BFC1C4",
    "lightSky": "F4F5F5",
    "crystalWhite": "FFFFFF",
  };
  static Color fromHex(String hexString) {
    hexString = _namedColors[hexString] ?? hexString;
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}

extension CustomFontWeight on FontWeight {
  static const FontWeight thin = FontWeight.w100;
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
}

Future<Map<String, String>> getHeader({String? authorizationToken}) async {
  return {
    "Content-Type": "application/json",
    "Authorization":
        (authorizationToken != null && authorizationToken.isNotEmpty)
        ? "Bearer $authorizationToken"
        : "",
    "Accept": "application/json",
  };
}

class InsufficientBalanceDialog extends StatelessWidget {
  const InsufficientBalanceDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10.0,
              offset: Offset(0.0, 10.0),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: HexColor.fromHex('darkRoom').withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet_outlined,
                size: 40,
                color: HexColor.fromHex('darkRoom'),
              ),
            ),
            const SizedBox(height: 20),

            // Title
            Text(
              'Insufficient Balance',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: HexColor.fromHex('darkRoom'),
              ),
            ),
            const SizedBox(height: 16),

            // Description
            Text(
              'You don’t have enough gold in your Vault to complete this transaction.Please buy some gold to proceed.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: HexColor.fromHex('concrete'),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 30),

            // Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: HexColor.fromHex('gold'),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Okay',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: HexColor.fromHex('darkRoom'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Alternative version with gradient background
class InsufficientBalanceDialogGradient extends StatelessWidget {
  const InsufficientBalanceDialogGradient({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.orange.shade50],
          ),
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 20.0,
              offset: Offset(0.0, 5.0),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon with animated container
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange.shade400, Colors.amber.shade600],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.shade200,
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.monetization_on_outlined,
                size: 45,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),

            // Title
            const Text(
              'Insufficient Balance',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 16),

            // Description
            Text(
              'To proceed with your gold investment, please ensure you have sufficient balance in your account.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 32),

            // Button with gradient
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange.shade500, Colors.amber.shade600],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.shade200,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Okay',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget getAssetImage(
  String assetName, {
  double? height,
  double? width,
  BoxFit? fit,
  double? scale,
}) {
  return Image.asset(
    "assets/images/$assetName",
    height: height,
    width: width,
    fit: fit,
    scale: scale,
  );
}

Widget getNetworkImage(
  String url, {
  double? height,
  double? width,
  BoxFit? fit,
  double? scale,
  Widget? categoryWidget,
  bool? useProvider,
}) {
  // return FastCachedImage(
  //   url: url,
  //   fit: fit,
  //   height: height,
  //   width: width,
  //   fadeInDuration: const Duration(milliseconds: 600),
  //   errorBuilder: (context, exception, stacktrace) {
  //     return categoryWidget ??
  //         getNetworkImage(
  //             'https://www.anelto.com/wp-content/uploads/2021/08/placeholder-image.png');
  //   },
  //   loadingBuilder: (context) {
  //     return Container();
  //   },
  // );
  return CachedNetworkImage(
    fit: fit,
    height: height,
    width: width,
    imageUrl: url,
    progressIndicatorBuilder: (context, url, downloadProgress) => Center(
      child: Shimmer(color: Colors.grey.shade500, child: Container()),
    ),
    errorWidget: (context, url, error) =>
        categoryWidget ??
        getNetworkImage(
          'https://www.anelto.com/wp-content/uploads/2021/08/placeholder-image.png',
        ),
  );
}

class PagePadding extends StatelessWidget {
  final Widget child;

  const PagePadding({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).size.width * 0.04,
        right: MediaQuery.of(context).size.width * 0.04,
        left: MediaQuery.of(context).size.width * 0.04,
        bottom: MediaQuery.of(context).size.width * 0.04,
      ),
      child: child,
    );
  }
}

class CustomButton extends StatefulWidget {
  final dynamic buttonText;
  final Color color;
  final Color? borderColor;
  final double height;
  final double width;
  final VoidCallback action;
  final bool? small;

  const CustomButton({
    super.key,
    required this.buttonText,
    required this.color,
    this.borderColor,
    required this.height,
    required this.width,
    required this.action,
    this.small,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: widget.width,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: widget.color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(widget.small == true ? 8 : 16),
          ),
          side: widget.borderColor != null
              ? BorderSide(
                  color: widget.borderColor ?? HexColor.fromHex('silver'),
                  width: 1,
                )
              : BorderSide.none,
        ),
        onPressed: widget.action,
        child: widget.buttonText is String
            ? Text(
                widget.buttonText,
                style: TextStyle(
                  fontWeight: widget.borderColor != null
                      ? CustomFontWeight.regular
                      : CustomFontWeight.medium,
                  fontSize: 14,
                  color: widget.borderColor != null
                      ? HexColor.fromHex('concrete')
                      : HexColor.fromHex('darkRoom'),
                ),
              )
            : widget.buttonText,
      ),
    );
  }
}

class BackButtonWithContainer extends StatelessWidget {
  final VoidCallback onPressed;
  const BackButtonWithContainer({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onPressed();
      },

      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          height: 24,
          width: 24,
          decoration: BoxDecoration(
            border: Border.all(color: HexColor.fromHex('darkRoom'), width: 1.5),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Center(
            child: Icon(Icons.arrow_back, size: 18, color: Colors.black),
          ),
        ),
      ),
    );
  }
}

buildCommonAppBar(
  label,
  onTap, {
  Color? color,
  bool? showBack,
  bool? showDrawer,
  Widget? iconButton,
  required BuildContext context,
}) {
  return Container(
    height: 60,
    color: Colors.white,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            showBack == true || showDrawer == true
                ? GestureDetector(
                    onTap: () {
                      onTap();
                    },
                    child: Container(
                      color: Colors.white,
                      width: 40,
                      height: 35,
                      child: showDrawer == true
                          ? const Icon(
                              Icons.menu,
                              weight: 100,
                              size: 22,
                              color: Colors.black,
                            )
                          : const Icon(
                              Icons.arrow_back_ios,
                              weight: 100,
                              size: 22,
                              color: Colors.black,
                            ),
                    ),
                  )
                : const SizedBox(width: 20),
            Text(
              label,
              style: const TextStyle(
                fontSize: 20,
                letterSpacing: 1,
                fontWeight: FontWeight.w900,
                color: Colors.black,
              ),
            ),
            // const SizedBox(
            //   width: 20,
            // ),
            // iconButton ??
            //     const SizedBox(
            //       width: 20,
            //     )
          ],
        ),
        Divider(thickness: 1, color: HexColor.fromHex("#858585")),
      ],
    ),
  );
}

class AccountDeletionPopup extends StatelessWidget {
  const AccountDeletionPopup({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.transparent,
      contentPadding: EdgeInsets.zero,
      content: Container(
        width: MediaQuery.of(context).size.width * 0.85,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.grey.shade50],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with gradient background
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: HexColor.fromHex('darkRoom'),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_remove_rounded,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Account Deleted',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Content section
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: HexColor.fromHex('crystalWhite'),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.red.shade100, width: 1),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.red.shade600,
                          size: 28,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Your account has been deleted by the admin.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade800,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Support contact section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: HexColor.fromHex('concrete'),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.blue.shade200, width: 1),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.phone_rounded,
                            color: HexColor.fromHex('darkRoom'),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Need more information?',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: HexColor.fromHex('crystalWhite'),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Call our support team',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.blue.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            // Add your call support logic here
                            _callSupport();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: HexColor.fromHex('gold'),
                            foregroundColor: Colors.black,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.phone, size: 18),
                              const SizedBox(width: 8),
                              const Text(
                                'Call',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.grey.shade600,
                            side: BorderSide(color: Colors.grey.shade300),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Close',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _callSupport() {
    // Add your phone call logic here
    // Example: launch('tel:+1234567890');
    print('Calling support...');
  }
}

class AlternateRichText extends StatelessWidget {
  final String textOne;
  final String textTwo;
  final TextStyle styleOne;
  final TextStyle styleTwo;
  AlternateRichText({
    required this.textOne,
    required this.textTwo,
    required styleOne,
    required styleTwo,
  }) : styleOne = styleOne,
       styleTwo = styleTwo;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Column(children: [Text(textOne, style: styleOne)]),
        Column(children: [Text(textTwo, style: styleTwo)]),
      ],
    );
  }
}

// class OtpScreenText extends StatelessWidget {
//   final String textOne;
//   final String textTwo;
//   final TextStyle styleOne;
//   final TextStyle styleTwo;
//   OtpScreenText({
//     required this.textOne,
//     required this.textTwo,
//     required styleOne,
//     required styleTwo,
//   }) : styleOne = styleOne,
//        styleTwo = styleTwo;

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(textOne, style: styleOne),
//         Expanded(
//           child: Tooltip(
//             waitDuration: Duration.zero,
//             message: textTwo,
//             child: Text(
//               textTwo,
//               style: styleTwo,
//               overflow: TextOverflow.ellipsis,
//               maxLines: 1,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

class ListWithFixedButtonAtBottom extends StatelessWidget {
  final List<Widget> children;
  final List<Widget> fixedAtBottomChild;

  const ListWithFixedButtonAtBottom({
    super.key,
    required this.children,
    required this.fixedAtBottomChild,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: children,
            ),
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).size.width * 0.02,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: fixedAtBottomChild,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
