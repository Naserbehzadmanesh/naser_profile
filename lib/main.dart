import 'dart:ui'; // برای استفاده از ImageFilter
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // پکیج برای باز کردن لینک
import 'package:font_awesome_flutter/font_awesome_flutter.dart'; // پکیج آیکون‌های اجتماعی

// --- 🎯 پکیج‌های جدید ---
import 'package:sensors_plus/sensors_plus.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:async';
import 'package:share_plus/share_plus.dart'; // <-- ۱. پکیج Share اضافه شد
import 'dart:convert'; // <-- برای ساخت vCard

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: ProfileCardScreen()),
    );
  }
}

class ProfileCardScreen extends StatefulWidget {
  const ProfileCardScreen({super.key});

  @override
  State<ProfileCardScreen> createState() => _ProfileCardScreenState();
}

class _ProfileCardScreenState extends State<ProfileCardScreen> {
  // 🌟 اطلاعات شخصی شما
  final String profileImageUrl = 'assets/images/profile.jpg';
  final String name = 'Naser Behzadmanesh';
  final String location = 'Tehran, Iran';
  final String jobTitle = 'Freelancer';
  final String phoneNumber = '+989355000419';
  final String email = 'naser_behzadmanesh@yahoo.com';
  final String googleEmail = 'apachi2012@gmail.com';

  // لینک‌های شبکه‌های اجتماعی
  final String githubUrl = 'https://github.com/Naserbehzadmanesh';
  final String instagramUrl =
      'https://www.instagram.com/naser_behzad?igsh=aTNqcjZzd2dzNTc2';
  final String telegramUrl = 'https://t.me/Nabz_990';

  final String profileLinkForSharing =
      'https://naserbehzadmanesh.github.io/naser_profile';

  // --- متغیرها برای افکت Tilt ---
  double _tiltX = 0.0;
  double _tiltY = 0.0;
  StreamSubscription? _sensorSubscription;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _sensorSubscription = accelerometerEventStream().listen((event) {
        const maxTilt = 0.15;

        setState(() {
          _tiltX = (event.y / 9.8).clamp(-1.0, 1.0) * maxTilt;
          _tiltY = -(event.x / 9.8).clamp(-1.0, 1.0) * maxTilt;
        });
      });
    }
  }

  @override
  void dispose() {
    _sensorSubscription?.cancel();
    super.dispose();
  }

  // تابع کمکی برای باز کردن URL
  void _launchURL(
    String url, {
    LaunchMode mode = LaunchMode.externalApplication,
  }) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: mode)) {
      print('Could not launch $url');
    }
  }

  // تابع ساخت و دانلود vCard
  void _downloadVCard() {
    String vCardString =
        """
BEGIN:VCARD
VERSION:3.0
FN:$name
ORG:$name
TITLE:$jobTitle
TEL;TYPE=CELL:$phoneNumber
EMAIL:$email
EMAIL:$googleEmail
URL:$githubUrl
URL:$instagramUrl
URL:$telegramUrl
END:VCARD
""";
    final Uri vCardUri = Uri.dataFromString(
      vCardString,
      mimeType: 'text/vcard',
      encoding: Encoding.getByName('utf-8'),
    );
    _launchURL(vCardUri.toString(), mode: LaunchMode.platformDefault);
  }

  // تابع اشتراک‌گذاری
  void _shareProfile(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    Share.share(
      'Check out Naser Behzadmanesh\'s profile: $profileLinkForSharing',
      subject: 'Naser Behzadmanesh - Profile',
      sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
    );
  }

  // --- توابع برای افکت Tilt در وب/دسکتاپ ---
  void _updateTiltFromMouse(PointerEvent details, BuildContext context) {
    final size = MediaQuery.of(context).size;
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    final mouseX = details.position.dx;
    final mouseY = details.position.dy;

    final dx = (mouseX - centerX) / centerX;
    final dy = (mouseY - centerY) / centerY;

    const maxTilt = 0.1;

    setState(() {
      _tiltX = -dy * maxTilt;
      _tiltY = dx * maxTilt;
    });
  }

  void _resetTilt(PointerEvent details) {
    setState(() {
      _tiltX = 0.0;
      _tiltY = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final transformMatrix = Matrix4.identity()
      ..setEntry(3, 2, 0.001)
      ..rotateX(_tiltX)
      ..rotateY(_tiltY);

    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/background_image.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          // انیمیشن‌های پس‌زمینه...
          MirrorAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(seconds: 11),
            builder: (context, value, child) {
              return Positioned(
                top: 260 - (value * 30),
                left: -80 + (value * 20),
                child: Opacity(opacity: 0.3 + (value * 0.3), child: child),
              );
            },
            child: Image.asset(
              'assets/images/circle_blur_1.png',
              width: 200,
              height: 200,
            ),
          ),
          MirrorAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(seconds: 15),
            builder: (context, value, child) {
              return Positioned(
                bottom: -5 + (value * 40),
                right: 50 - (value * 30),
                child: Opacity(opacity: 0.4 + (value * 0.2), child: child),
              );
            },
            child: Image.asset(
              'assets/images/circle_blur_2.png',
              width: 250,
              height: 250,
            ),
          ),
          MirrorAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(seconds: 12),
            builder: (context, value, child) {
              return Positioned(
                top: 30 + (value * 50),
                right: 160 + (value * 40),
                child: Opacity(
                  opacity: 0.5 + (value * 0.3),
                  child: Transform.rotate(angle: value * 0.5, child: child),
                ),
              );
            },
            child: Image.asset(
              'assets/images/cursor.png',
              width: 80,
              height: 80,
            ),
          ),

          // ۲. کارت پروفایل گلس‌مورفیسم
          Center(
            child: MouseRegion(
              onHover: (details) => _updateTiltFromMouse(details, context),
              onExit: _resetTilt,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                curve: Curves.easeOut,
                transformAlignment: Alignment.center,
                transform: kIsWeb ? transformMatrix : transformMatrix,
                child: GlassCard(
                  width: MediaQuery.of(context).size.width * 0.9,
                  height: 500, // <-- ارتفاع کارت به 500 برگردانده شد
                  borderRadius: BorderRadius.circular(20.0),
                  glassColor: Colors.black.withOpacity(0.25),
                  borderColor: Colors.white.withOpacity(0.3),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // بخش بالای کارت (پروفایل)
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 57,
                              backgroundColor: Colors.white.withOpacity(0.8),
                              child: CircleAvatar(
                                radius: 55,
                                backgroundImage: AssetImage(profileImageUrl),
                                backgroundColor: Colors.grey[200],
                              ),
                            ),
                            const SizedBox(width: 17),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Icon(
                                      FontAwesomeIcons.laptopCode,
                                      color: Colors.white.withOpacity(0.8),
                                      size: 13,
                                    ),
                                    const SizedBox(width: 9),
                                    Text(
                                      jobTitle,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.9),
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Icon(
                                      FontAwesomeIcons.locationDot,
                                      color: Colors.white.withOpacity(0.8),
                                      size: 13,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      location,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.9),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),

                        // ************************************************
                        // ** 🎯 تغییر اصلی اینجاست 🎯 **
                        // ************************************************

                        // بخش میانی: دکمه‌های اصلی (حالا شامل vCard و Share هم می‌شود)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              GlassButton(
                                text: phoneNumber,
                                icon: FontAwesomeIcons.mobileScreen,
                                onTap: () => _launchURL('tel:$phoneNumber'),
                              ),
                              const SizedBox(height: 10),
                              GlassButton(
                                text: email, // ایمیل یاهو
                                icon: FontAwesomeIcons.yahoo,
                                onTap: () => _launchURL('mailto:$email'),
                              ),
                              const SizedBox(height: 10),
                              GlassButton(
                                text: 'GitHub Profile',
                                icon: FontAwesomeIcons.github,
                                onTap: () => _launchURL(githubUrl),
                              ),

                              // --- دکمه‌های جدید به اینجا منتقل شدند ---
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: GlassButton(
                                      text: 'vCard',
                                      icon: FontAwesomeIcons.addressCard,
                                      onTap: _downloadVCard,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: GlassButton(
                                      text: 'Share',
                                      icon: FontAwesomeIcons.squareShareNodes,
                                      onTap: () => _shareProfile(context),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // ************************************************
                        // ** 🎯 پایان تغییر 🎯 **
                        // ************************************************

                        // بخش پایین: دکمه‌های شبکه‌های اجتماعی
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GlassIconButtonWithGradient(
                              icon: FontAwesomeIcons.instagram,
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF833AB4),
                                  Color(0xFFFD1D1D),
                                  Color(0xFFFCAF45),
                                ],
                                begin: Alignment.bottomLeft,
                                end: Alignment.topRight,
                              ),
                              onTap: () => _launchURL(instagramUrl),
                            ),
                            const SizedBox(width: 20),
                            GlassIconButton(
                              icon: FontAwesomeIcons.telegram,
                              iconColor: const Color(0xFF26A5E4),
                              onTap: () => _launchURL(telegramUrl),
                            ),
                            const SizedBox(width: 20),
                            GlassIconButtonWithGradient(
                              icon: FontAwesomeIcons.google,
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFDB4437),
                                  Color(0xFFF4B400),
                                  Color(0xFF0F9D58),
                                  Color(0xFF4285F4),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              onTap: () => _launchURL('mailto:$googleEmail'),
                            ),
                          ],
                        ),

                        // --- بخش vCard و Share از اینجا حذف شد ---
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// ویجت‌های کمکی (بدون تغییر)
// -----------------------------------------------------------------------------

class GlassCard extends StatelessWidget {
  final double? width;
  final double height;
  final Widget child;
  final double blurSigmaX;
  final double blurSigmaY;
  final Color glassColor;
  final Color borderColor;
  final BorderRadiusGeometry? borderRadius;
  final List<BoxShadow>? boxShadow;

  const GlassCard({
    super.key,
    this.width,
    required this.height,
    required this.child,
    this.blurSigmaX = 10.0,
    this.blurSigmaY = 10.0,
    this.glassColor = Colors.white30,
    this.borderColor = Colors.white54,
    this.borderRadius,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(20.0),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          children: [
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurSigmaX, sigmaY: blurSigmaY),
              child: Container(),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: glassColor,
                borderRadius: borderRadius ?? BorderRadius.circular(20.0),
                border: Border.all(color: borderColor, width: 1.0),
                boxShadow: boxShadow,
              ),
              child: Center(child: child),
            ),
          ],
        ),
      ),
    );
  }
}

class GlassButton extends StatefulWidget {
  final String text;
  final IconData icon;
  final VoidCallback onTap;

  const GlassButton({
    super.key,
    required this.text,
    required this.icon,
    required this.onTap,
  });

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _isHovering = false;
  bool _isTapped = false;

  @override
  Widget build(BuildContext context) {
    final bool isInteracting = _isHovering || _isTapped;

    return MouseRegion(
      onHover: (event) => setState(() => _isHovering = true),
      onExit: (event) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isTapped = true),
        onTapUp: (_) {
          setState(() => _isTapped = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isTapped = false),
        child: GlassCard(
          height: 50,
          borderRadius: BorderRadius.circular(25.0),
          blurSigmaX: 8.0,
          blurSigmaY: 8.0,
          glassColor: isInteracting
              ? Colors.white.withOpacity(0.3)
              : Colors.black.withOpacity(0.25),
          borderColor: isInteracting
              ? Colors.white.withOpacity(0.6)
              : Colors.white.withOpacity(0.3),
          boxShadow: [
            BoxShadow(
              color: isInteracting
                  ? Colors.white.withOpacity(0.2)
                  : Colors.white.withOpacity(0.0),
              blurRadius: isInteracting ? 16.0 : 8.0,
              offset: const Offset(0, 0),
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(widget.icon, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    widget.text,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GlassIconButton extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;
  final double size;

  const GlassIconButton({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.onTap,
    this.size = 55.0,
  });

  @override
  State<GlassIconButton> createState() => _GlassIconButtonState();
}

class _GlassIconButtonState extends State<GlassIconButton> {
  bool _isHovering = false;
  bool _isTapped = false;

  @override
  Widget build(BuildContext context) {
    final bool isInteracting = _isHovering || _isTapped;

    return MouseRegion(
      onHover: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isTapped = true),
        onTapUp: (_) {
          setState(() => _isTapped = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isTapped = false),
        child: GlassCard(
          width: widget.size,
          height: widget.size,
          borderRadius: BorderRadius.circular(widget.size / 2),
          blurSigmaX: 8.0,
          blurSigmaY: 8.0,
          glassColor: isInteracting
              ? Colors.white.withOpacity(0.3)
              : Colors.black.withOpacity(0.25),
          borderColor: isInteracting
              ? Colors.white.withOpacity(0.6)
              : Colors.white.withOpacity(0.3),
          boxShadow: [
            BoxShadow(
              color: isInteracting
                  ? Colors.white.withOpacity(0.2)
                  : Colors.white.withOpacity(0.0),
              blurRadius: isInteracting ? 16.0 : 8.0,
              offset: const Offset(0, 0),
            ),
          ],
          child: Icon(
            widget.icon,
            color: widget.iconColor,
            size: widget.size * 0.5,
          ),
        ),
      ),
    );
  }
}

class GlassIconButtonWithGradient extends StatefulWidget {
  final IconData icon;
  final Gradient gradient;
  final VoidCallback onTap;
  final double size;

  const GlassIconButtonWithGradient({
    super.key,
    required this.icon,
    required this.gradient,
    required this.onTap,
    this.size = 55.0,
  });

  @override
  State<GlassIconButtonWithGradient> createState() =>
      _GlassIconButtonWithGradientState();
}

class _GlassIconButtonWithGradientState
    extends State<GlassIconButtonWithGradient> {
  bool _isHovering = false;
  bool _isTapped = false;

  @override
  Widget build(BuildContext context) {
    final bool isInteracting = _isHovering || _isTapped;

    return MouseRegion(
      onHover: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isTapped = true),
        onTapUp: (_) {
          setState(() => _isTapped = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isTapped = false),
        child: GlassCard(
          width: widget.size,
          height: widget.size,
          borderRadius: BorderRadius.circular(widget.size / 2),
          blurSigmaX: 8.0,
          blurSigmaY: 8.0,
          glassColor: isInteracting
              ? Colors.white.withOpacity(0.3)
              : Colors.black.withOpacity(0.25),
          borderColor: isInteracting
              ? Colors.white.withOpacity(0.6)
              : Colors.white.withOpacity(0.3),
          boxShadow: [
            BoxShadow(
              color: isInteracting
                  ? Colors.white.withOpacity(0.2)
                  : Colors.white.withOpacity(0.0),
              blurRadius: isInteracting ? 16.0 : 8.0,
              offset: const Offset(0, 0),
            ),
          ],
          child: ShaderMask(
            shaderCallback: (Rect bounds) {
              return widget.gradient.createShader(bounds);
            },
            child: Icon(
              widget.icon,
              color: Colors.white,
              size: widget.size * 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
