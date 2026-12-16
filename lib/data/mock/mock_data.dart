import '../models/models.dart';

/// Seed data for the mock repositories. Every screen has something to show
/// without a backend. Prices are in piastres (100 = 1 EGP).

const List<Staff> mockStaff = <Staff>[
  Staff(
    id: 'staff-1',
    name: 'أحمد حجازي',
    role: StaffRole.supervisor,
    branchName: 'فرع سموحة',
    shift: '5 م - 1 ص',
    salary: 1200000,
  ),
  Staff(
    id: 'staff-2',
    name: 'مصطفى كامل',
    role: StaffRole.employee,
    branchName: 'فرع سموحة',
    shift: '11 ص - 7 م',
    salary: 650000,
  ),
  Staff(
    id: 'staff-3',
    name: 'نور الهدى',
    role: StaffRole.employee,
    branchName: 'فرع سموحة',
    shift: '5 م - 1 ص',
    salary: 600000,
  ),
  Staff(
    id: 'staff-4',
    name: 'سارة إبراهيم',
    role: StaffRole.employee,
    branchName: 'فرع سموحة',
    shift: '11 ص - 7 م',
    salary: 580000,
  ),
  Staff(
    id: 'staff-5',
    name: 'عمرو صبحي',
    role: StaffRole.employee,
    branchName: 'فرع سموحة',
    shift: '2 م - 10 م',
    salary: 550000,
    isActive: false,
  ),
];

const List<CatalogItem> mockCatalog = <CatalogItem>[
  // Lens types
  CatalogItem(
    id: 'lens-1',
    code: 'LN-SV',
    name: 'عدسة سنجل فيجن',
    kind: CatalogKind.lens,
    category: 'عدسات طبية',
    salePrice: 45000,
    quantity: 40,
  ),
  CatalogItem(
    id: 'lens-2',
    code: 'LN-BLUE',
    name: 'عدسة بلو كت',
    kind: CatalogKind.lens,
    category: 'عدسات طبية',
    salePrice: 65000,
    quantity: 25,
  ),
  CatalogItem(
    id: 'lens-3',
    code: 'LN-PROG',
    name: 'عدسة بروجريسيف',
    kind: CatalogKind.lens,
    category: 'عدسات طبية',
    salePrice: 125000,
    quantity: 12,
  ),
  CatalogItem(
    id: 'lens-4',
    code: 'LN-PHOTO',
    name: 'عدسة فوتوكروميك',
    kind: CatalogKind.lens,
    category: 'عدسات طبية',
    salePrice: 145000,
    quantity: 8,
  ),
  // Frames
  CatalogItem(
    id: 'frame-1',
    code: 'FR-1001',
    name: 'إطار رجالي كلاسيك',
    kind: CatalogKind.frame,
    category: 'إطارات',
    brand: 'Ray Ban',
    color: 'أسود',
    salePrice: 185000,
    quantity: 4,
  ),
  CatalogItem(
    id: 'frame-2',
    code: 'FR-1002',
    name: 'إطار حريمي نحيف',
    kind: CatalogKind.frame,
    category: 'إطارات',
    brand: 'Vogue',
    color: 'ذهبي',
    salePrice: 145000,
    quantity: 6,
  ),
  CatalogItem(
    id: 'frame-3',
    code: 'FR-1003',
    name: 'إطار أطفال مرن',
    kind: CatalogKind.frame,
    category: 'إطارات',
    brand: 'Kids Flex',
    color: 'أزرق',
    salePrice: 85000,
    quantity: 9,
  ),
  CatalogItem(
    id: 'frame-4',
    code: 'FR-1004',
    name: 'إطار تايتانيوم خفيف',
    kind: CatalogKind.frame,
    category: 'إطارات',
    brand: 'Silhouette',
    color: 'فضي',
    salePrice: 320000,
    quantity: 2,
  ),
  CatalogItem(
    id: 'frame-5',
    code: 'FR-1005',
    name: 'إطار شمس رجالي',
    kind: CatalogKind.frame,
    category: 'إطارات شمس',
    brand: 'Police',
    color: 'بني',
    salePrice: 210000,
    quantity: 3,
  ),
  CatalogItem(
    id: 'frame-6',
    code: 'FR-1006',
    name: 'إطار حريمي دائري',
    kind: CatalogKind.frame,
    category: 'إطارات',
    brand: 'Miu Miu',
    color: 'وردي',
    salePrice: 265000,
    quantity: 1,
  ),
  CatalogItem(
    id: 'frame-7',
    code: 'FR-1007',
    name: 'إطار رجالي مربع',
    kind: CatalogKind.frame,
    category: 'إطارات',
    brand: 'Oakley',
    color: 'رمادي',
    salePrice: 245000,
    quantity: 3,
  ),
  CatalogItem(
    id: 'frame-8',
    code: 'FR-1008',
    name: 'إطار حريمي كات آي',
    kind: CatalogKind.frame,
    category: 'إطارات',
    brand: 'Dolce',
    color: 'أسود',
    salePrice: 198000,
    quantity: 5,
  ),
  CatalogItem(
    id: 'frame-9',
    code: 'FR-1009',
    name: 'إطار شمس حريمي',
    kind: CatalogKind.frame,
    category: 'إطارات شمس',
    brand: 'Guess',
    color: 'بيج',
    salePrice: 175000,
    quantity: 2,
  ),
  CatalogItem(
    id: 'frame-10',
    code: 'FR-1010',
    name: 'إطار أطفال بلاستيك',
    kind: CatalogKind.frame,
    category: 'إطارات',
    brand: 'Kids Flex',
    color: 'أخضر',
    salePrice: 75000,
    quantity: 7,
  ),
  CatalogItem(
    id: 'frame-11',
    code: 'FR-1011',
    name: 'إطار تايتانيوم بيضاوي',
    kind: CatalogKind.frame,
    category: 'إطارات',
    brand: 'Silhouette',
    color: 'أسود',
    salePrice: 295000,
    quantity: 0,
  ),
  CatalogItem(
    id: 'frame-12',
    code: 'FR-1012',
    name: 'إطار رجالي نصف إطار',
    kind: CatalogKind.frame,
    category: 'إطارات',
    brand: 'Police',
    color: 'فضي',
    salePrice: 165000,
    quantity: 4,
  ),
  // Repair services
  CatalogItem(
    id: 'repair-1',
    code: 'RP-LENS',
    name: 'تركيب عدسة',
    kind: CatalogKind.repairService,
    category: 'تصليح',
    salePrice: 15000,
  ),
  CatalogItem(
    id: 'repair-2',
    code: 'RP-FRAME',
    name: 'لحام / إصلاح إطار',
    kind: CatalogKind.repairService,
    category: 'تصليح',
    salePrice: 25000,
  ),
  CatalogItem(
    id: 'repair-3',
    code: 'RP-SCREW',
    name: 'ضبط وتغيير مسامير',
    kind: CatalogKind.repairService,
    category: 'تصليح',
    salePrice: 5000,
  ),
  // Accessories
  CatalogItem(
    id: 'acc-1',
    code: 'AC-CASE',
    name: 'جراب نضارة',
    kind: CatalogKind.accessory,
    category: 'إكسسوار',
    salePrice: 12000,
    quantity: 20,
  ),
  CatalogItem(
    id: 'acc-2',
    code: 'AC-CLOTH',
    name: 'قطعة تنظيف',
    kind: CatalogKind.accessory,
    category: 'إكسسوار',
    salePrice: 3000,
    quantity: 35,
  ),
];

/// Orders seeded so the dashboard matches the design's sample numbers:
/// 24 orders today, 20,600 in sales, 16,240 collected, 2,180 in expenses, and
/// the three newest movements read +1,270 مكتبة النخبة, -180 مصروف توصيل and
/// +650 عميلات لو فات.
List<Order> seedOrders() {
  final DateTime now = DateTime.now();
  DateTime today(int hour, int minute) =>
      DateTime(now.year, now.month, now.day, hour, minute);
  DateTime daysAgo(int days, int hour, int minute) =>
      today(hour, minute).subtract(Duration(days: days));

  const List<String> names = <String>[
    'محمد سمير',
    'سارة عبد الرحمن',
    'عمرو خالد',
    'هدى مصطفى',
    'ياسر فتحي',
    'دعاء إبراهيم',
    'أيمن الشريف',
    'منى رشاد',
    'طارق حسين',
    'نيرة سالم',
    'شريف عبده',
    'ريهام فؤاد',
    'حسام الدين',
    'لمياء نبيل',
    'كريم منصور',
    'أميرة جمال',
    'وليد سامي',
    'سلمى رأفت',
    'إيهاب عادل',
    'نهى كامل',
    'أحمد زكي',
    'مروة أنور',
  ];

  final List<Order> orders = <Order>[];
  int seq = 0;
  String nextLine() {
    seq++;
    return 'line-$seq';
  }

  // 22 orders from the morning: 20 at 880 / 680 paid, 2 at 540 / 360 paid.
  for (int i = 0; i < 22; i++) {
    final bool small = i >= 20;
    final int total = small ? 54000 : 88000;
    final int paid = small ? 36000 : 68000;
    final int no = 1021 + i;
    final bool isFrame = i % 3 == 2;
    final DateTime at = today(9, 5).add(Duration(minutes: i * 10));

    orders.add(
      Order(
        id: 'order-$no',
        orderNo: no,
        customerName: names[i],
        customerPhone:
            '0100${(1000000 + i * 1377).toString().padLeft(7, '0')}',
        type: isFrame ? OrderType.frames : OrderType.prescription,
        status: OrderStatus.delivered,
        lines: <OrderLine>[
          OrderLine(
            id: nextLine(),
            description: isFrame ? 'إطار حريمي نحيف' : 'عدسة سنجل فيجن',
            quantity: 1,
            unitPrice: total,
            catalogItemId: isFrame ? 'frame-2' : 'lens-1',
          ),
        ],
        discount: 0,
        paymentState: paid >= total ? PaymentState.paid : PaymentState.partial,
        amountPaid: paid,
        createdAt: at,
        createdById: i.isEven ? 'staff-2' : 'staff-3',
        createdByName: i.isEven ? 'مصطفى كامل' : 'نور الهدى',
        prescription: isFrame
            ? null
            : const Prescription(
                right: EyePrescription(sph: -1.5, cyl: -0.5, axis: 90, pd: 32),
                left: EyePrescription(sph: -1.25, cyl: -0.25, axis: 85, pd: 31.5),
              ),
      ),
    );
  }

  // The two newest orders of the day, matching the design's transaction list.
  orders.add(
    Order(
      id: 'order-1042',
      orderNo: 1042,
      customerName: 'عميلات لو فات',
      customerPhone: '01004455667',
      type: OrderType.prescription,
      status: OrderStatus.ready,
      lines: <OrderLine>[
        OrderLine(
          id: nextLine(),
          description: 'عدسة بلو كت',
          quantity: 1,
          unitPrice: 65000,
          catalogItemId: 'lens-2',
        ),
      ],
      discount: 0,
      paymentState: PaymentState.paid,
      amountPaid: 65000,
      createdAt: today(13, 10),
      createdById: 'staff-3',
      createdByName: 'نور الهدى',
      prescription: const Prescription(
        right: EyePrescription(sph: -2.0, cyl: -0.75, axis: 95, pd: 33),
        left: EyePrescription(sph: -1.75, cyl: -0.5, axis: 80, pd: 32),
      ),
    ),
  );

  orders.add(
    Order(
      id: 'order-1043',
      orderNo: 1043,
      customerName: 'مكتبة النخبة',
      customerPhone: '01122334455',
      type: OrderType.frames,
      status: OrderStatus.delivered,
      lines: <OrderLine>[
        OrderLine(
          id: nextLine(),
          description: 'إطار رجالي كلاسيك',
          quantity: 1,
          unitPrice: 127000,
          catalogItemId: 'frame-1',
        ),
      ],
      discount: 0,
      paymentState: PaymentState.paid,
      amountPaid: 127000,
      createdAt: today(16, 15),
      createdById: 'staff-2',
      createdByName: 'مصطفى كامل',
    ),
  );

  // Two orders from yesterday, so the lists and the reports have history.
  orders.add(
    Order(
      id: 'order-1015',
      orderNo: 1015,
      customerName: 'محمود عادل',
      customerPhone: '01099887766',
      type: OrderType.prescription,
      status: OrderStatus.delivered,
      lines: <OrderLine>[
        OrderLine(
          id: nextLine(),
          description: 'عدسة بروجريسيف',
          quantity: 2,
          unitPrice: 112500,
          catalogItemId: 'lens-3',
        ),
      ],
      discount: 0,
      paymentState: PaymentState.paid,
      amountPaid: 225000,
      createdAt: daysAgo(1, 12, 10),
      createdById: 'staff-3',
      createdByName: 'نور الهدى',
      prescription: const Prescription(
        right: EyePrescription(sph: 2.0, add: 2.0, pd: 33),
        left: EyePrescription(sph: 1.75, add: 2.0, pd: 32.5),
      ),
    ),
  );

  orders.add(
    Order(
      id: 'order-1016',
      orderNo: 1016,
      customerName: 'إيمان حسن',
      customerPhone: '01555667788',
      type: OrderType.repair,
      status: OrderStatus.delivered,
      lines: <OrderLine>[
        OrderLine(
          id: nextLine(),
          description: 'لحام / إصلاح إطار',
          quantity: 1,
          unitPrice: 25000,
          catalogItemId: 'repair-2',
        ),
        OrderLine(
          id: nextLine(),
          description: 'جراب نضارة',
          quantity: 1,
          unitPrice: 12000,
          catalogItemId: 'acc-1',
        ),
      ],
      discount: 0,
      paymentState: PaymentState.paid,
      amountPaid: 37000,
      createdAt: daysAgo(1, 17, 30),
      createdById: 'staff-2',
      createdByName: 'مصطفى كامل',
      repair: RepairDetails(
        glassesType: 'نضارة طبية معدنية',
        fault: 'الذراع اليمين مكسورة من المفصل',
        deliveryDate: daysAgo(0, 12, 0),
        notes: 'اتسلمت في نفس اليوم',
      ),
    ),
  );

  return orders;
}

/// Seeded expenses. Today's two add up to 2,180, matching the design.
List<Expense> seedExpenses() {
  final DateTime now = DateTime.now();
  DateTime today(int hour, int minute) =>
      DateTime(now.year, now.month, now.day, hour, minute);
  DateTime daysAgo(int days, int hour, int minute) =>
      today(hour, minute).subtract(Duration(days: days));

  return <Expense>[
    Expense(
      id: 'exp-1',
      description: 'مصروف توصيل',
      category: 'أخرى',
      amount: 18000,
      date: today(14, 40),
      enteredByName: 'نور الهدى',
    ),
    Expense(
      id: 'exp-2',
      description: 'مستلزمات تغليف',
      category: 'أخرى',
      amount: 200000,
      date: today(9, 30),
      enteredByName: 'مصطفى كامل',
    ),
    Expense(
      id: 'exp-3',
      description: 'حملة إعلانات إنستجرام',
      category: 'تسويق',
      amount: 150000,
      date: daysAgo(1, 15, 0),
      enteredByName: 'أحمد حجازي',
    ),
    Expense(
      id: 'exp-4',
      description: 'فاتورة كهرباء الشهر',
      category: 'كهرباء',
      amount: 285000,
      date: daysAgo(2, 11, 0),
      enteredByName: 'أحمد حجازي',
    ),
    Expense(
      id: 'exp-5',
      description: 'صيانة جهاز قياس النظر',
      category: 'صيانة',
      amount: 90000,
      date: daysAgo(3, 13, 0),
      enteredByName: 'نور الهدى',
    ),
    Expense(
      id: 'exp-6',
      description: 'إيجار المحل - الشهر الحالي',
      category: 'إيجار',
      amount: 900000,
      date: daysAgo(5, 10, 0),
      enteredByName: 'أحمد حجازي',
    ),
  ];
}

/// Two past shifts and the open one.
List<Shift> seedShifts() {
  final DateTime now = DateTime.now();
  final DateTime todayOpen = DateTime(now.year, now.month, now.day, 9);
  return <Shift>[
    Shift(
      id: 'shift-3',
      openedAt: todayOpen,
      openingCash: 300000,
      collectedCash: 1324000,
      isOpen: true,
      openedByName: 'مصطفى كامل',
      sessionNo: 3,
    ),
    Shift(
      id: 'shift-2',
      openedAt: todayOpen.subtract(const Duration(hours: 12)),
      closedAt: todayOpen.subtract(const Duration(minutes: 20)),
      openingCash: 50000,
      collectedCash: 425000,
      isOpen: false,
      openedByName: 'نور الهدى',
      sessionNo: 2,
    ),
    Shift(
      id: 'shift-1',
      openedAt: todayOpen.subtract(const Duration(days: 1, hours: 12)),
      closedAt: todayOpen.subtract(const Duration(days: 1, minutes: 15)),
      openingCash: 50000,
      collectedCash: 268000,
      isOpen: false,
      openedByName: 'مصطفى كامل',
      sessionNo: 1,
    ),
  ];
}

const List<StockLevel> mockStockLevels = <StockLevel>[
  StockLevel(
    category: 'إطارات',
    quantity: 38,
    capacity: 60,
    lowThreshold: 12,
  ),
  StockLevel(
    category: 'عدسات',
    quantity: 54,
    capacity: 80,
    lowThreshold: 15,
  ),
  StockLevel(
    category: 'إكسسوارات',
    quantity: 9,
    capacity: 40,
    lowThreshold: 10,
  ),
  StockLevel(
    category: 'خدمات',
    quantity: 22,
    capacity: 30,
    lowThreshold: 5,
  ),
];

List<StockBatch> seedBatches() {
  final DateTime now = DateTime.now();
  return <StockBatch>[
    StockBatch(
      id: 'batch-3',
      batchNo: 'B-1043',
      supplier: 'النيل للبصريات',
      model: 'Ray Ban RB2140',
      category: 'إطارات',
      itemCount: 12,
      totalCost: 1440000,
      receivedAt: now.subtract(const Duration(hours: 5)),
    ),
    StockBatch(
      id: 'batch-2',
      batchNo: 'B-1042',
      supplier: 'ميديكا لينز',
      model: 'عدسات بلو كت 1.56',
      category: 'عدسات',
      itemCount: 40,
      totalCost: 980000,
      receivedAt: now.subtract(const Duration(days: 2)),
    ),
    StockBatch(
      id: 'batch-1',
      batchNo: 'B-1041',
      supplier: 'أوبتكال جروب',
      model: 'إطارات أطفال مرنة',
      category: 'إطارات',
      itemCount: 20,
      totalCost: 620000,
      receivedAt: now.subtract(const Duration(days: 4)),
    ),
  ];
}

List<PriceEntry> seedPrices() {
  final DateTime now = DateTime.now();
  return <PriceEntry>[
    PriceEntry(
      id: 'price-1',
      classification: 'عدسات',
      name: 'عدسة سنجل فيجن',
      salePrice: 45000,
      updatedAt: now.subtract(const Duration(days: 1)),
    ),
    PriceEntry(
      id: 'price-2',
      classification: 'عدسات',
      name: 'عدسة بلو كت',
      salePrice: 65000,
      updatedAt: now.subtract(const Duration(days: 1)),
    ),
    PriceEntry(
      id: 'price-3',
      classification: 'عدسات',
      name: 'عدسة بروجريسيف',
      salePrice: 125000,
      updatedAt: now.subtract(const Duration(days: 3)),
    ),
    PriceEntry(
      id: 'price-4',
      classification: 'إطارات',
      name: 'إطار رجالي كلاسيك',
      salePrice: 185000,
      updatedAt: now.subtract(const Duration(days: 6)),
    ),
    PriceEntry(
      id: 'price-5',
      classification: 'إطارات',
      name: 'إطار حريمي نحيف',
      salePrice: 145000,
      updatedAt: now.subtract(const Duration(days: 6)),
    ),
    PriceEntry(
      id: 'price-6',
      classification: 'خدمات',
      name: 'تركيب عدسة',
      salePrice: 15000,
      updatedAt: now.subtract(const Duration(days: 10)),
    ),
    PriceEntry(
      id: 'price-7',
      classification: 'خدمات',
      name: 'لحام / إصلاح إطار',
      salePrice: 25000,
      updatedAt: now.subtract(const Duration(days: 10)),
    ),
    PriceEntry(
      id: 'price-8',
      classification: 'إكسسوارات',
      name: 'جراب نضارة',
      salePrice: 12000,
      updatedAt: now.subtract(const Duration(days: 12)),
    ),
  ];
}
