import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'micro/liquid_copy.dart';

final catalog = <WidgetbookNode>[
  WidgetbookFolder(
    name: 'Micro-interactions',
    children: [
      WidgetbookComponent(
        name: 'Liquid Copy',
        useCases: [
          WidgetbookUseCase(
            name: 'Default',
            builder: (context) => ColoredBox(
              color: const Color(0xFF08080A),
              child: Center(
                child: LiquidCopy(
                  link: context.knobs.string(label: 'Link', initialValue: 'example.com/v2'),
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  ),
];
