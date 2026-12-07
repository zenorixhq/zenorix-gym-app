/// Anatomical vector muscle paths extracted from Unit45-Muscle-Map.svg (viewBox: 0 0 936 855).
class MuscleMapSvgPaths {
  static const double viewBoxWidth = 936;
  static const double viewBoxHeight = 855;

  /// 4-tier Unit 45 muscle heatmap palette:
  /// 0 = Untargeted (#D9D9DD), 1 = Light (#FACC15), 2 = Moderate (#FB923C), 3 = Intense (#EF4444)
  static const List<String> paletteHex = [
    '#D9D9DD',
    '#FACC15',
    '#FB923C',
    '#EF4444',
  ];

  static const Map<String, String> labels = {
    'chest': 'Chest',
    'front-delts': 'Front delts',
    'biceps': 'Biceps',
    'forearms': 'Forearms',
    'obliques': 'Obliques',
    'abs': 'Abs',
    'quads': 'Quads',
    'adductors': 'Adductors',
    'shins': 'Shins',
    'traps': 'Traps',
    'rear-delts': 'Rear delts',
    'upper-back': 'Upper back',
    'triceps': 'Triceps',
    'lats': 'Lats',
    'lower-back': 'Lower back',
    'glutes': 'Glutes',
    'hamstrings': 'Hamstrings',
    'calves': 'Calves',
  };

  static const List<String> frontIds = [
    'chest',
    'front-delts',
    'biceps',
    'forearms',
    'obliques',
    'abs',
    'quads',
    'adductors',
    'shins',
  ];

  static const List<String> backIds = [
    'traps',
    'rear-delts',
    'upper-back',
    'triceps',
    'lats',
    'lower-back',
    'glutes',
    'hamstrings',
    'calves',
  ];

  static const Map<String, String> svgGroups = {
    'chest': '<g id="chest" data-muscle="chest" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M140 184 Q154 148 190 150 Q214 148 216 181 Q219 212 208 224 Q193 239 163 233 Q143 229 141 212Z"/><path transform="translate(440 0) scale(-1 1)" d="M140 184 Q154 148 190 150 Q214 148 216 181 Q219 212 208 224 Q193 239 163 233 Q143 229 141 212Z"/></g>',
    'front-delts': '<g id="front-delts" data-muscle="front-delts" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M96 220 Q89 163 115 144 Q135 130 158 142 L180 149 Q158 151 141 181 Q113 199 96 220Z"/><path transform="translate(440 0) scale(-1 1)" d="M96 220 Q89 163 115 144 Q135 130 158 142 L180 149 Q158 151 141 181 Q113 199 96 220Z"/></g>',
    'biceps': '<g id="biceps" data-muscle="biceps" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M138 186 Q140 213 134 239 Q123 267 102 282 L97 291 L85 291 Q77 265 86 238 Q104 207 138 186Z"/><path transform="translate(440 0) scale(-1 1)" d="M138 186 Q140 213 134 239 Q123 267 102 282 L97 291 L85 291 Q77 265 86 238 Q104 207 138 186Z"/></g>',
    'forearms': '<g id="forearms" data-muscle="forearms" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M78 258 Q80 283 86 294 L101 286 L114 303 Q111 321 98 341 L67 389 L38 380 Q46 349 51 319 Q57 284 78 258Z"/><path transform="translate(440 0) scale(-1 1)" d="M78 258 Q80 283 86 294 L101 286 L114 303 Q111 321 98 341 L67 389 L38 380 Q46 349 51 319 Q57 284 78 258Z"/><path d="M565 258 Q565 281 576 296 L588 310 L605 294 Q605 316 587 347 L555 391 L526 383 Q534 347 538 319 Q544 286 565 258Z"/><path transform="translate(1424 0) scale(-1 1)" d="M565 258 Q565 281 576 296 L588 310 L605 294 Q605 316 587 347 L555 391 L526 383 Q534 347 538 319 Q544 286 565 258Z"/></g>',
    'obliques': '<g id="obliques" data-muscle="obliques" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M145 229 Q160 238 180 237 Q173 256 178 277 L176 326 Q177 342 187 362 L189 383 Q175 363 151 353 Q151 320 149 283Z"/><path transform="translate(440 0) scale(-1 1)" d="M145 229 Q160 238 180 237 Q173 256 178 277 L176 326 Q177 342 187 362 L189 383 Q175 363 151 353 Q151 320 149 283Z"/></g>',
    'abs': '<g id="abs" data-muscle="abs" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M216 228 Q220 235 217 255 Q198 261 179 274 Q173 254 184 236Z M218 260 L217 289 Q197 290 180 294 L181 279 Q198 264 218 260Z M216 294 Q220 309 214 321 Q199 326 181 326 L181 298Z"/><path transform="translate(440 0) scale(-1 1)" d="M216 228 Q220 235 217 255 Q198 261 179 274 Q173 254 184 236Z M218 260 L217 289 Q197 290 180 294 L181 279 Q198 264 218 260Z M216 294 Q220 309 214 321 Q199 326 181 326 L181 298Z"/><path d="M183 331 Q206 328 220 324 Q234 328 257 331 Q257 346 248 366 L244 392 L228 432 L212 432 L196 393 L191 365 Q183 348 183 331Z"/></g>',
    'quads': '<g id="quads" data-muscle="quads" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M145 366 Q160 375 174 402 Q194 440 201 491 Q208 545 196 591 Q188 602 184 587 Q177 563 167 572 L153 596 Q138 570 135 530 Q131 460 145 366Z"/><path transform="translate(440 0) scale(-1 1)" d="M145 366 Q160 375 174 402 Q194 440 201 491 Q208 545 196 591 Q188 602 184 587 Q177 563 167 572 L153 596 Q138 570 135 530 Q131 460 145 366Z"/></g>',
    'adductors': '<g id="adductors" data-muscle="adductors" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M177 372 Q190 391 199 418 L218 453 Q218 505 208 547 Q204 450 178 406Z"/><path transform="translate(440 0) scale(-1 1)" d="M177 372 Q190 391 199 418 L218 453 Q218 505 208 547 Q204 450 178 406Z"/></g>',
    'shins': '<g id="shins" data-muscle="shins" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M148 614 Q164 628 168 666 L177 772 L152 780 Q146 730 140 688 Q136 645 148 614Z"/><path transform="translate(440 0) scale(-1 1)" d="M148 614 Q164 628 168 666 L177 772 L152 780 Q146 730 140 688 Q136 645 148 614Z"/></g>',
    'traps': '<g id="traps" data-muscle="traps" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M692 70 L711 69 Q715 105 698 123 Q677 139 631 148 L607 143 Q637 133 667 122 Q693 113 692 70Z M658 158 L709 167 L709 250 Q680 226 658 158Z"/><path transform="translate(1424 0) scale(-1 1)" d="M692 70 L711 69 Q715 105 698 123 Q677 139 631 148 L607 143 Q637 133 667 122 Q693 113 692 70Z M658 158 L709 167 L709 250 Q680 226 658 158Z"/></g>',
    'rear-delts': '<g id="rear-delts" data-muscle="rear-delts" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M586 204 Q584 163 603 150 Q618 140 650 153 Q642 171 624 188Z"/><path transform="translate(1424 0) scale(-1 1)" d="M586 204 Q584 163 603 150 Q618 140 650 153 Q642 171 624 188Z"/></g>',
    'upper-back': '<g id="upper-back" data-muscle="upper-back" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M648 171 L662 172 Q674 191 666 212 Q644 207 626 194Z M628 198 Q645 211 666 216 Q648 221 628 215Z"/><path transform="translate(1424 0) scale(-1 1)" d="M648 171 L662 172 Q674 191 666 212 Q644 207 626 194Z M628 198 Q645 211 666 216 Q648 221 628 215Z"/></g>',
    'triceps': '<g id="triceps" data-muscle="triceps" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M623 192 L625 213 Q603 235 598 233 Q579 258 575 285 Q565 255 578 228 L593 204Z M626 216 Q631 249 622 261 L590 304 Q583 283 594 259 L602 236Z"/><path transform="translate(1424 0) scale(-1 1)" d="M623 192 L625 213 Q603 235 598 233 Q579 258 575 285 Q565 255 578 228 L593 204Z M626 216 Q631 249 622 261 L590 304 Q583 283 594 259 L602 236Z"/></g>',
    'lats': '<g id="lats" data-muscle="lats" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M630 216 Q655 223 678 214 Q687 234 708 254 Q708 274 699 299 Q697 324 686 336 Q657 320 644 291 Q632 262 630 216Z"/><path transform="translate(1424 0) scale(-1 1)" d="M630 216 Q655 223 678 214 Q687 234 708 254 Q708 274 699 299 Q697 324 686 336 Q657 320 644 291 Q632 262 630 216Z"/></g>',
    'lower-back': '<g id="lower-back" data-muscle="lower-back" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M643 300 Q657 324 686 341 Q690 371 710 394 L710 413 Q694 380 683 350 Q670 329 642 353Z"/><path transform="translate(1424 0) scale(-1 1)" d="M643 300 Q657 324 686 341 Q690 371 710 394 L710 413 Q694 380 683 350 Q670 329 642 353Z"/></g>',
    'glutes': '<g id="glutes" data-muscle="glutes" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M643 354 Q665 334 681 344 Q689 374 710 397 L710 429 Q710 451 682 451 Q650 449 637 475 Q630 452 635 405Z"/><path transform="translate(1424 0) scale(-1 1)" d="M643 354 Q665 334 681 344 Q689 374 710 397 L710 429 Q710 451 682 451 Q650 449 637 475 Q630 452 635 405Z"/></g>',
    'hamstrings': '<g id="hamstrings" data-muscle="hamstrings" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M637 474 Q646 455 666 455 Q691 456 708 445 Q706 501 695 544 L688 585 Q674 578 665 560 L655 584 L638 589 Q624 545 629 504Z"/><path transform="translate(1424 0) scale(-1 1)" d="M637 474 Q646 455 666 455 Q691 456 708 445 Q706 501 695 544 L688 585 Q674 578 665 560 L655 584 L638 589 Q624 545 629 504Z"/></g>',
    'calves': '<g id="calves" data-muscle="calves" fill="{COLOR}" stroke="#CFCFD3" stroke-width="1.6" stroke-linejoin="round"><path d="M642 590 Q652 580 659 590 L665 606 Q671 585 683 585 Q691 608 686 639 Q694 685 683 716 Q676 738 666 725 L659 714 Q650 731 640 719 Q627 704 631 662Z"/><path transform="translate(1424 0) scale(-1 1)" d="M642 590 Q652 580 659 590 L665 606 Q671 585 683 585 Q691 608 686 639 Q694 685 683 716 Q676 738 666 725 L659 714 Q650 731 640 719 Q627 704 631 662Z"/></g>',
  };

  /// Builds an SVG string containing all 18 muscle groups colored by [muscleHexColors].
  static String buildOverlaySvg(
    Map<String, String> muscleHexColors, {
    String? selectedMuscleId,
  }) {
    final buffer = StringBuffer(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 936 855">',
    );
    for (final entry in svgGroups.entries) {
      final hex = muscleHexColors[entry.key] ?? paletteHex[0];
      final isSelected = selectedMuscleId == entry.key;
      final opacity = (selectedMuscleId != null && !isSelected) ? '0.45' : '0.92';
      final group = entry.value.replaceAll('{COLOR}', hex);
      buffer.write('<g opacity="$opacity">$group</g>');
    }
    buffer.write('</svg>');
    return buffer.toString();
  }
}
