import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'base/demo/demo_frame.dart';
import 'base/demo/demos.dart';
import 'base/skeleton.dart';
import 'login/aurora_login.dart';
import 'login/catch_button_login.dart';
import 'login/dots_to_otp.dart';
import 'login/otp_login.dart';
import 'login/slingshot_password.dart';
import 'micro/cart_stepper.dart';
import 'micro/elastic_volume.dart';
import 'micro/hold_to_delete.dart';
import 'micro/liquid_copy.dart';
import 'micro/live_search.dart';
import 'micro/share_bloom.dart';
import 'micro/slide_to_pay.dart';
import 'micro/theme_switch.dart';
import 'micro/voice_note.dart';
import 'shop/demo/shop_demos.dart';
import 'signup/live_profile_sign_up.dart';

final catalog = <WidgetbookNode>[
  WidgetbookFolder(
    name: 'Base components',
    children: [
      _base('Bottom Sheet', (context) => const SheetDemo()),
      _base('Bottom Navigation', (context) => const NavigationDemo()),
      _base('Scroll Snap', (context) => const SnapDemo()),
      _base('Swipe to Dismiss', (context) => const SwipeDemo()),
      _base(
        'Pull to Refresh',
        (context) => RefreshDemo(offline: context.knobs.boolean(label: 'Offline', initialValue: false)),
      ),
      _base(
        'Skeleton Loading',
        (context) => SkeletonDemo(
          answer: context.knobs.object.dropdown(
            label: 'Answer',
            options: const [LoadState.ready, LoadState.empty, LoadState.failed],
            initialOption: LoadState.ready,
            labelBuilder: (state) => switch (state) {
              LoadState.empty => 'No books',
              LoadState.failed => 'An error',
              _ => 'Books',
            },
          ),
        ),
      ),
      _base('Floating Action Button', (context) => const FloatingActionDemo()),
      _base('Sticky Header', (context) => const StickyDemo()),
    ],
  ),
  WidgetbookFolder(
    name: 'Shop effects',
    children: [
      _base('Liquid Glass', (context) => const GlassDemo()),
      _base('Shimmer Button', (context) => const ShimmerDemo()),
      _base('Fly to Cart', (context) => const FlyToCartDemo()),
      // Needs a pointer that can hover, so it has no phone form.
      WidgetbookComponent(
        name: 'Image Hover Swap',
        useCases: [
          WidgetbookUseCase(name: 'Desktop', builder: (context) => const DemoFrame.desktop(child: HoverSwapDemo())),
        ],
      ),
      _base('Marquee', (context) => const MarqueeDemo()),
      _base('Quick View', (context) => const QuickViewDemo()),
      _base('Sticky Add to Cart', (context) => const StickyBuyDemo()),
    ],
  ),
  WidgetbookFolder(
    name: 'Micro-interactions',
    children: [
      _component(
        'Liquid Copy',
        (context) => LiquidCopy(link: context.knobs.string(label: 'Link', initialValue: 'example.com/v2')),
      ),
      _component('Hold to Delete', (context) => const HoldToDelete()),
      _component('Slide to Pay', (context) => const SlideToPay()),
      _component('Voice Note', (context) => const VoiceNote()),
      _component('Elastic Volume', (context) => const ElasticVolume()),
      _component('Share Bloom', (context) => const ShareBloom()),
      _component('Live Search', (context) => const LiveSearch()),
      _component('Cart Stepper', (context) => const CartStepper()),
      _component('Theme Switch', (context) => const ThemeSwitch()),
    ],
  ),
  WidgetbookFolder(
    name: 'Screens',
    children: [
      _component(
        'OTP Login',
        (context) => OtpLogin(code: context.knobs.string(label: 'Code', initialValue: '123456')),
      ),
      _component('Catch the Button', (context) => const CatchButtonLogin()),
      _component('Aurora Login', (context) => const AuroraLogin()),
      _component('Slingshot Password', (context) => const SlingshotPassword()),
      _component(
        'Dots to OTP',
        (context) => DotsToOtp(code: context.knobs.string(label: 'Code', initialValue: '123456')),
      ),
      _component('Live Profile Sign-up', (context) => const LiveProfileSignUp()),
    ],
  ),
];

WidgetbookComponent _component(String name, WidgetBuilder builder) => WidgetbookComponent(
      name: name,
      useCases: [
        WidgetbookUseCase(
          name: 'Default',
          builder: (context) => ColoredBox(color: const Color(0xFF08080A), child: Center(child: builder(context))),
        ),
      ],
    );

/// A base component in both of its forms.
WidgetbookComponent _base(String name, WidgetBuilder builder) => WidgetbookComponent(
      name: name,
      useCases: [
        WidgetbookUseCase(name: 'Phone', builder: (context) => DemoFrame.phone(child: builder(context))),
        WidgetbookUseCase(name: 'Desktop', builder: (context) => DemoFrame.desktop(child: builder(context))),
      ],
    );
