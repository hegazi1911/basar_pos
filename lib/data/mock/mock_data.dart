import '../models/models.dart';

/// Seed data for the mock repositories. Every screen has something to show
/// without a backend. Prices are in piastres (100 = 1 EGP).

const List<Staff> mockStaff = <Staff>[
  Staff(
    id: 'staff-1',
    name: 'أحمد منصور',
    role: StaffRole.supervisor,
    branchName: 'فرع سموحة',
    shift: 'كامل',
    salary: 1200000,
    jobTitle: 'مدير الفرع',
  ),
  Staff(
    id: 'staff-2',
    name: 'محمد السيد',
    role: StaffRole.employee,
    branchName: 'فرع سموحة',
    shift: 'صباحية',
    salary: 750000,
    jobTitle: 'موظف مبيعات',
  ),
  Staff(
    id: 'staff-3',
    name: 'نورا خالد',
    role: StaffRole.employee,
    branchName: 'فرع سموحة',
    shift: 'مسائية',
    salary: 750000,
    jobTitle: 'موظفة مبيعات',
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

/// A small, believable day. Six orders today (two partly paid, one unpaid),
/// three yesterday, so every figure on the dashboard and in the reports is
/// computed from these rows rather than written by hand.
List<Order> seedOrders() {
  final DateTime now = DateTime.now();
  DateTime today(int hour, int minute) =>
      DateTime(now.year, now.month, now.day, hour, minute);
  DateTime yesterday(int hour, int minute) =>
      today(hour, minute).subtract(const Duration(days: 1));

  int seq = 0;
  String nextLine() {
    seq++;
    return 'line-$seq';
  }

  final List<Order> orders = <Order>[
    Order(
      id: 'order-1041',
      orderNo: 1041,
      customerName: 'هالة فؤاد',
      customerPhone: '01001234567',
      type: OrderType.prescription,
      status: OrderStatus.ready,
      lines: <OrderLine>[
        OrderLine(
          id: nextLine(),
          description: 'عدسة بلو كت',
          quantity: 1,
          unitPrice: 80000,
          catalogItemId: 'lens-2',
        ),
        OrderLine(
          id: nextLine(),
          description: 'تركيب عدسة',
          quantity: 1,
          unitPrice: 45000,
          catalogItemId: 'repair-1',
        ),
      ],
      discount: 0,
      paymentState: PaymentState.partial,
      amountPaid: 50000,
      createdAt: today(9, 40),
      createdById: 'staff-2',
      createdByName: 'محمد السيد',
      prescription: const Prescription(
        right: EyePrescription(sph: -1.25, cyl: -0.5, axis: 90, pd: 32),
        left: EyePrescription(sph: -1.0, cyl: -0.25, axis: 85, pd: 31.5),
        notes: 'بتشتكي من صداع بعد الشغل',
      ),
    ),
    Order(
      id: 'order-1042',
      orderNo: 1042,
      customerName: 'كريم السيد',
      customerPhone: '01122334455',
      type: OrderType.frames,
      status: OrderStatus.delivered,
      lines: <OrderLine>[
        OrderLine(
          id: nextLine(),
          description: 'إطار رجالي كلاسيك',
          quantity: 1,
          unitPrice: 185000,
          catalogItemId: 'frame-1',
        ),
      ],
      discount: 0,
      paymentState: PaymentState.paid,
      amountPaid: 185000,
      createdAt: today(10, 20),
      createdById: 'staff-2',
      createdByName: 'محمد السيد',
    ),
    Order(
      id: 'order-1043',
      orderNo: 1043,
      customerName: 'سلمى عبد الله',
      customerPhone: '01233445566',
      type: OrderType.repair,
      status: OrderStatus.inProgress,
      lines: <OrderLine>[
        OrderLine(
          id: nextLine(),
          description: 'لحام / إصلاح إطار',
          quantity: 1,
          unitPrice: 25000,
          catalogItemId: 'repair-2',
        ),
      ],
      discount: 0,
      paymentState: PaymentState.unpaid,
      amountPaid: 0,
      createdAt: today(11, 5),
      createdById: 'staff-3',
      createdByName: 'نورا خالد',
      repair: RepairDetails(
        glassesType: 'نضارة طبية معدنية',
        fault: 'الذراع اليمين مكسورة من المفصل',
        deliveryDate: today(17, 0),
        notes: 'هتتسلم النهاردة لو خلصت',
      ),
    ),
    Order(
      id: 'order-1044',
      orderNo: 1044,
      customerName: 'عميلات لو فات',
      customerPhone: '01004455667',
      type: OrderType.prescription,
      status: OrderStatus.labOrdered,
      lines: <OrderLine>[
        OrderLine(
          id: nextLine(),
          description: 'عدسة سنجل فيجن',
          quantity: 1,
          unitPrice: 65000,
          catalogItemId: 'lens-1',
        ),
      ],
      discount: 0,
      paymentState: PaymentState.partial,
      amountPaid: 30000,
      createdAt: today(13, 10),
      createdById: 'staff-3',
      createdByName: 'نورا خالد',
      prescription: const Prescription(
        right: EyePrescription(sph: -2.0, cyl: -0.75, axis: 95, pd: 33),
        left: EyePrescription(sph: -1.75, cyl: -0.5, axis: 80, pd: 32),
      ),
    ),
    Order(
      id: 'order-1045',
      orderNo: 1045,
      customerName: 'مكتبة النخبة',
      customerPhone: '01122334455',
      type: OrderType.frames,
      status: OrderStatus.delivered,
      lines: <OrderLine>[
        OrderLine(
          id: nextLine(),
          description: 'إطار حريمي نحيف',
          quantity: 1,
          unitPrice: 127000,
          catalogItemId: 'frame-2',
        ),
      ],
      discount: 0,
      paymentState: PaymentState.paid,
      amountPaid: 127000,
      createdAt: today(14, 25),
      createdById: 'staff-2',
      createdByName: 'محمد السيد',
    ),
    Order(
      id: 'order-1046',
      orderNo: 1046,
      customerName: 'محمود عادل',
      customerPhone: '01099887766',
      type: OrderType.prescription,
      status: OrderStatus.labReceived,
      lines: <OrderLine>[
        OrderLine(
          id: nextLine(),
          description: 'عدسة فوتوكروميك',
          quantity: 1,
          unitPrice: 90000,
          catalogItemId: 'lens-4',
        ),
      ],
      discount: 0,
      paymentState: PaymentState.paid,
      amountPaid: 90000,
      createdAt: today(16, 15),
      createdById: 'staff-3',
      createdByName: 'نورا خالد',
      prescription: const Prescription(
        right: EyePrescription(sph: 2.0, add: 2.0, pd: 33),
        left: EyePrescription(sph: 1.75, add: 2.0, pd: 32.5),
      ),
    ),
    // Yesterday, inside yesterday's shift window (03:00 - 11:00).
    // A week of ordinary days, so the month has enough in it for the monthly
    // figures to mean something. Three orders a day, all fully paid.
    for (int day = 2; day <= 7; day++)
      for (int slot = 0; slot < 3; slot++)
        Order(
          id: 'order-${1000 + day * 10 + slot}',
          orderNo: 1000 + day * 10 + slot,
          customerName: <String>[
            'عميل نقدي',
            'شركة النور',
            'أحمد فتحي',
            'مريم سمير',
            'خالد عبد الله',
            'سلمى فؤاد',
          ][(day + slot) % 6],
          customerPhone: '0100${(2000000 + day * 100 + slot).toString().substring(0, 7)}',
          type: slot == 1 ? OrderType.frames : OrderType.prescription,
          status: OrderStatus.delivered,
          lines: <OrderLine>[
            OrderLine(
              id: nextLine(),
              description: slot == 1 ? 'إطار حريمي نحيف' : 'عدسة بلو كت',
              quantity: 1,
              unitPrice: <int>[450000, 380000, 320000][slot],
              catalogItemId: slot == 1 ? 'frame-2' : 'lens-2',
            ),
          ],
          discount: 0,
          paymentState: PaymentState.paid,
          amountPaid: <int>[450000, 380000, 320000][slot],
          createdAt: DateTime(
            now.year,
            now.month,
            now.day,
            10 + slot * 3,
            20,
          ).subtract(Duration(days: day)),
          createdById: slot.isEven ? 'staff-2' : 'staff-3',
          createdByName: slot.isEven ? 'محمد السيد' : 'نورا خالد',
        ),
    Order(
      id: 'order-1037',
      orderNo: 1037,
      customerName: 'منى رشاد',
      customerPhone: '01277889900',
      type: OrderType.prescription,
      status: OrderStatus.delivered,
      lines: <OrderLine>[
        OrderLine(
          id: nextLine(),
          description: 'عدسة بروجريسيف',
          quantity: 1,
          unitPrice: 160000,
          catalogItemId: 'lens-3',
        ),
      ],
      discount: 0,
      paymentState: PaymentState.paid,
      amountPaid: 160000,
      createdAt: yesterday(3, 30),
      createdById: 'staff-3',
      createdByName: 'نورا خالد',
    ),
    Order(
      id: 'order-1038',
      orderNo: 1038,
      customerName: 'طارق حسين',
      customerPhone: '01566778899',
      type: OrderType.frames,
      status: OrderStatus.delivered,
      lines: <OrderLine>[
        OrderLine(
          id: nextLine(),
          description: 'إطار شمس رجالي',
          quantity: 1,
          unitPrice: 210000,
          catalogItemId: 'frame-5',
        ),
      ],
      discount: 0,
      paymentState: PaymentState.partial,
      amountPaid: 180000,
      createdAt: yesterday(7, 15),
      createdById: 'staff-2',
      createdByName: 'محمد السيد',
    ),
    Order(
      id: 'order-1039',
      orderNo: 1039,
      customerName: 'نهى كامل',
      customerPhone: '01033445566',
      type: OrderType.repair,
      status: OrderStatus.delivered,
      lines: <OrderLine>[
        OrderLine(
          id: nextLine(),
          description: 'ضبط وتغيير مسامير',
          quantity: 1,
          unitPrice: 5000,
          catalogItemId: 'repair-3',
        ),
        OrderLine(
          id: nextLine(),
          description: 'جراب نضارة',
          quantity: 1,
          unitPrice: 55000,
          catalogItemId: 'acc-1',
        ),
      ],
      discount: 0,
      paymentState: PaymentState.paid,
      amountPaid: 60000,
      createdAt: yesterday(10, 40),
      createdById: 'staff-2',
      createdByName: 'محمد السيد',
    ),
  ];

  // المواصفات على بنود العدسات، والتاريخ اللي العميل هيستلم فيه. كل تاريخ
  // محسوب من تاريخ الأوردر نفسه، مفيش رقم مكتوب بالإيد.
  const Map<String, List<String>> lensSpecs = <String, List<String>>{
    'order-1041': <String>['سنجل فيجن', '1.61', 'بلو كت', 'بدون صبغة'],
    'order-1044': <String>['سنجل فيجن', '1.56', 'بدون طلاء', 'بدون صبغة'],
    'order-1046': <String>['سنجل فيجن', '1.67', 'مضاد للانعكاس', 'فوتوكروميك'],
    'order-1037': <String>['بروجريسيف', '1.67', 'مضاد للانعكاس', 'بدون صبغة'],
  };

  return <Order>[
    for (final Order order in orders)
      order.copyWith(
        promisedAt: order.promisedAt ??
            order.createdAt.add(const Duration(days: 2)),
        lines: <OrderLine>[
          for (final OrderLine line in order.lines)
            if (line.catalogItemId != null &&
                line.catalogItemId!.startsWith('lens') &&
                lensSpecs[order.id] != null)
              line.copyWith(
                lensType: lensSpecs[order.id]![0],
                lensIndex: lensSpecs[order.id]![1],
                coating: lensSpecs[order.id]![2],
                tint: lensSpecs[order.id]![3],
              )
            else
              line,
        ],
      ),
  ];
}

/// Two expenses today and one yesterday, all small and ordinary.
List<Expense> seedExpenses() {
  final DateTime now = DateTime.now();
  DateTime today(int hour, int minute) =>
      DateTime(now.year, now.month, now.day, hour, minute);
  DateTime yesterday(int hour, int minute) =>
      today(hour, minute).subtract(const Duration(days: 1));

  return <Expense>[
    Expense(
      id: 'exp-1',
      description: 'مصروف توصيل',
      category: 'أخرى',
      amount: 18000,
      date: today(14, 40),
      enteredByName: 'نورا خالد',
    ),
    Expense(
      id: 'exp-2',
      description: 'بوفيه الفرع',
      category: 'أخرى',
      amount: 12000,
      date: today(12, 10),
      enteredByName: 'محمد السيد',
    ),
    Expense(
      id: 'exp-7',
      description: 'صيانة مكيف',
      category: 'صيانة',
      amount: 25000,
      date: today(10, 12),
      enteredByName: 'نورا خالد',
    ),
    Expense(
      id: 'exp-3',
      description: 'فاتورة كهرباء',
      category: 'كهرباء',
      amount: 45000,
      date: yesterday(9, 30),
      enteredByName: 'أحمد حجازي',
    ),
    Expense(
      id: 'exp-4',
      description: 'حملة إعلانات إنستجرام',
      category: 'تسويق',
      amount: 150000,
      date: yesterday(18, 30),
      enteredByName: 'أحمد حجازي',
    ),
    Expense(
      id: 'exp-5',
      description: 'إيجار المحل - الشهر الحالي',
      category: 'إيجار',
      amount: 900000,
      date: today(10, 0).subtract(const Duration(days: 12)),
      enteredByName: 'أحمد حجازي',
    ),
  ];
}

/// One open shift today and one closed shift yesterday. Their collected
/// amounts are not stored here: the repository works them out from the orders
/// created while each shift was open.
List<Shift> seedShifts() {
  final DateTime now = DateTime.now();
  final DateTime todayOpen = DateTime(now.year, now.month, now.day, 9);
  final DateTime yesterdayOpen =
      todayOpen.subtract(const Duration(days: 1)).subtract(const Duration(hours: 6));

  return <Shift>[
    Shift(
      id: 'shift-2',
      title: 'الوردية الصباحية',
      openedAt: todayOpen,
      openingCash: 300000,
      collectedCash: 0,
      isOpen: true,
      openedByName: 'محمد السيد',
      sessionNo: 2,
    ),
    Shift(
      id: 'shift-1',
      title: 'وردية أمس',
      openedAt: yesterdayOpen,
      closedAt: yesterdayOpen.add(const Duration(hours: 8)),
      openingCash: 250000,
      collectedCash: 0,
      isOpen: false,
      openedByName: 'نورا خالد',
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
      category: 'سنجل فيجن',
      updatedAt: now.subtract(const Duration(days: 1)),
    ),
    PriceEntry(
      id: 'price-2',
      classification: 'عدسات',
      name: 'عدسة بلو كت',
      salePrice: 65000,
      category: 'بلو كت',
      updatedAt: now.subtract(const Duration(days: 1)),
    ),
    PriceEntry(
      id: 'price-3',
      classification: 'عدسات',
      name: 'عدسة بروجريسيف',
      salePrice: 125000,
      category: 'بروجريسيف',
      updatedAt: now.subtract(const Duration(days: 3)),
    ),
    PriceEntry(
      id: 'price-4',
      classification: 'إطارات',
      name: 'إطار رجالي كلاسيك',
      salePrice: 185000,
      category: 'رجالي',
      updatedAt: now.subtract(const Duration(days: 6)),
    ),
    PriceEntry(
      id: 'price-5',
      classification: 'إطارات',
      name: 'إطار حريمي نحيف',
      salePrice: 145000,
      category: 'حريمي',
      updatedAt: now.subtract(const Duration(days: 6)),
    ),
    PriceEntry(
      id: 'price-6',
      classification: 'خدمات',
      name: 'تركيب عدسة',
      salePrice: 15000,
      category: 'تركيب',
      updatedAt: now.subtract(const Duration(days: 10)),
    ),
    PriceEntry(
      id: 'price-7',
      classification: 'خدمات',
      name: 'لحام / إصلاح إطار',
      salePrice: 25000,
      category: 'لحام',
      updatedAt: now.subtract(const Duration(days: 10)),
    ),
    PriceEntry(
      id: 'price-8',
      classification: 'إكسسوارات',
      name: 'جراب نضارة',
      salePrice: 12000,
      category: 'إكسسوار',
      updatedAt: now.subtract(const Duration(days: 12)),
    ),
  ];
}
