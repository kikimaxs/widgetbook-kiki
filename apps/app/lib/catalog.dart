import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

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
import 'signup/live_profile_sign_up.dart';

final catalog = <WidgetbookNode>[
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
