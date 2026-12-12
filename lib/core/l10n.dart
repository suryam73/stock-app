import 'package:flutter/widgets.dart';

/// Plain-language strings for the two languages the shop uses.
/// Every screen reads them through `context.l`, so switching language in
/// Settings changes the whole app immediately.
class L {
  const L(this.ta);
  final bool ta;

  String _(String en, String taText) => ta ? taText : en;

  /// Same as [_] for callers outside this file.
  String t(String en, String taText) => _(en, taText);

  // App / general ---------------------------------------------------------
  String get appName => 'ClothStock';
  String get tagline =>
      _('Billing and stock for your cloth shop', 'உங்கள் துணிக்கடைக்கான பில் மற்றும் இருப்பு');
  String get chooseLanguage => _('Choose your language', 'உங்கள் மொழியைத் தேர்ந்தெடுங்கள்');
  String get chooseLanguageSub => _(
    'You can change this later in Settings.',
    'இதை பின்னர் அமைப்புகளில் மாற்றலாம்.',
  );
  String get english => _('English', 'ஆங்கிலம்');
  String get tamil => _('தமிழ்', 'தமிழ்');
  String get continueLabel => _('Continue', 'தொடரவும்');
  String get back => _('Back', 'பின்');
  String get cancel => _('Cancel', 'ரத்து');
  String get save => _('Save', 'சேமி');
  String get saveChanges => _('Save changes', 'மாற்றங்களைச் சேமி');
  String get done => _('Done', 'முடிந்தது');
  String get next => _('Next', 'அடுத்து');
  String get add => _('Add', 'சேர்');
  String get edit => _('Edit', 'திருத்து');
  String get delete => _('Delete', 'நீக்கு');
  String get remove => _('Remove', 'நீக்கு');
  String get close => _('Close', 'மூடு');
  String get search => _('Search', 'தேடு');
  String get all => _('All', 'அனைத்தும்');
  String get today => _('Today', 'இன்று');
  String get week => _('This week', 'இந்த வாரம்');
  String get month => _('This month', 'இந்த மாதம்');
  String get noData => _('Nothing here yet', 'இங்கே இன்னும் எதுவும் இல்லை');
  String get comingSoon =>
      _('This part is coming in the next step.', 'இந்தப் பகுதி அடுத்த படியில் வரும்.');
  String get retry => _('Try again', 'மீண்டும் முயற்சி');
  String get optional => _('Optional', 'விருப்பம்');
  String get required => _('Required', 'கட்டாயம்');
  String get share => _('Share', 'பகிர்');
  String get view => _('View', 'பார்');
  String get viewAll => _('View all', 'அனைத்தையும் பார்');
  String get items => _('items', 'பொருட்கள்');
  String get item => _('item', 'பொருள்');
  String get quantity => _('Quantity', 'அளவு');
  String get price => _('Price', 'விலை');
  String get total => _('Total', 'மொத்தம்');
  String get subtotal => _('Subtotal', 'துணை மொத்தம்');
  String get discount => _('Discount', 'தள்ளுபடி');
  String get paid => _('Paid', 'செலுத்தப்பட்டது');
  String get balance => _('Balance', 'பாக்கி');
  String get due => _('Due', 'பாக்கி');
  String get change => _('Change', 'மீதம்');
  String get amount => _('Amount', 'தொகை');
  String get date => _('Date', 'தேதி');
  String get notes => _('Notes', 'குறிப்புகள்');
  String get name => _('Name', 'பெயர்');
  String get phone => _('Phone', 'தொலைபேசி');
  String get address => _('Address', 'முகவரி');
  String get category => _('Category', 'வகை');
  String get colour => _('Colour', 'நிறம்');
  String get unit => _('Unit', 'அளவு வகை');
  String get meter => _('Meter', 'மீட்டர்');
  String get piece => _('Piece', 'துண்டு');
  String get stock => _('Stock', 'இருப்பு');
  String get cost => _('Cost', 'விலை');
  String get profit => _('Profit', 'லாபம்');
  String get actions => _('Actions', 'செயல்கள்');
  String get more => _('More', 'மேலும்');
  String get helper => _('Helper', 'உதவியாளர்');
  String get helperCanSeeProfit => _(
    'Helper can see profit',
    'உதவியாளர் லாபத்தைப் பார்க்கலாம்',
  );
  String get helperCanSellBelowCost => _(
    'Helper can sell below cost',
    'உதவியாளர் வாங்கிய விலைக்குக் கீழே விற்கலாம்',
  );
  String get darkAppearance => _('Dark appearance', 'இருண்ட தோற்றம்');
  String get yourClothShop => _('Your cloth shop', 'உங்கள் துணிக்கடை');
  String get confirm => _('Confirm', 'உறுதி செய்');
  String get yes => _('Yes', 'ஆம்');
  String get no => _('No', 'இல்லை');
  String get somethingWentWrong =>
      _('Something went wrong. Please try again.', 'ஏதோ தவறு நடந்தது. மீண்டும் முயற்சிக்கவும்.');
  String get saved => _('Saved', 'சேமிக்கப்பட்டது');
  String get requiredField => _('Please fill this', 'இதை நிரப்புங்கள்');
  String get invalidNumber => _('Enter a valid number', 'சரியான எண்ணை உள்ளிடுங்கள்');

  // Navigation ------------------------------------------------------------
  String get navHome => _('Home', 'முகப்பு');
  String get navBills => _('Bills', 'பில்கள்');
  String get navSell => _('Sell', 'விற்பனை');
  String get navStock => _('Stock', 'இருப்பு');
  String get navMore => _('More', 'மேலும்');
  String get home => _('Home', 'முகப்பு');
  String get bills => _('Bills', 'பில்கள்');
  String get sell => _('Sell', 'விற்பனை');
  String get stockTab => _('Stock', 'இருப்பு');

  // Greetings / dashboard -------------------------------------------------
  String get goodMorning => _('Good morning', 'காலை வணக்கம்');
  String get goodAfternoon => _('Good afternoon', 'மதிய வணக்கம்');
  String get goodEvening => _('Good evening', 'மாலை வணக்கம்');
  String get yourShop => _('Your shop', 'உங்கள் கடை');
  String get todaySales => _("Today's sales", 'இன்றைய விற்பனை');
  String get quickActions => _('Quick actions', 'விரைவு செயல்கள்');
  String get newSale => _('New sale', 'புதிய விற்பனை');
  String get addStock => _('Add stock', 'இருப்பு சேர்');
  String get returnItems => _('Return', 'திருப்பம்');
  String get reports => _('Reports', 'அறிக்கைகள்');
  String get needsAttention => _('Needs attention', 'கவனம் தேவை');
  String get toCollect => _('To collect', 'வசூலிக்க வேண்டியது');
  String get toPay => _('To pay', 'செலுத்த வேண்டியது');
  String get lowStock => _('Low stock', 'குறைந்த இருப்பு');
  String get lowStockCount => _('Low stock items', 'குறைந்த இருப்பு பொருட்கள்');
  String get recentBills => _('Recent bills', 'சமீபத்திய பில்கள்');
  String get noBillsYet => _('No bills yet', 'இன்னும் பில் இல்லை');
  String get noBillsSub => _(
    'Your first bill will appear here.',
    'உங்கள் முதல் பில் இங்கே தோன்றும்.',
  );
  String get addFirstProduct => _('Add your first product', 'உங்கள் முதல் பொருளைச் சேர்');
  String get addFirstProductSub => _(
    'Add cloth, price and stock once. Then selling is just a few taps.',
    'துணி, விலை, இருப்பை ஒருமுறை சேர்க்கவும். பிறகு விற்பனை சில தட்டல்களில் முடியும்.',
  );
  String get noLowStock => _('Everything is well stocked', 'அனைத்தும் போதுமான இருப்பில் உள்ளது');
  String get viewStock => _('View stock', 'இருப்பைப் பார்');
  String get cash => _('Cash', 'ரொக்கம்');
  String get upi => _('UPI', 'யுபிஐ');
  String get card => _('Card', 'கார்டு');
  String get credit => _('Credit', 'கடன்');
  String get billsToday => _('bills today', 'இன்றைய பில்கள்');
  String get noSalesToday => _('No sales yet today', 'இன்று இன்னும் விற்பனை இல்லை');

  // Sell ------------------------------------------------------------------
  String get sellTitle => _('New sale', 'புதிய விற்பனை');
  String get findProduct => _('Find a product', 'பொருளைத் தேடுங்கள்');
  String get cartEmpty => _('Your bill is empty', 'உங்கள் பில் காலியாக உள்ளது');
  String get cartEmptySub => _(
    'Tap a product to add it. You can change quantity in the bill.',
    'பொருளைத் தட்டி சேர்க்கவும். பில்லில் அளவை மாற்றலாம்.',
  );
  String get reviewBill => _('Review bill', 'பில்லைப் பார்');
  String get bill => _('Bill', 'பில்');
  String get clearCart => _('Clear bill', 'பில்லை காலி செய்');
  String get clearCartConfirm => _(
    'Remove all items from this bill?',
    'இந்த பில்லில் உள்ள அனைத்து பொருட்களையும் நீக்கவா?',
  );
  String get checkout => _('Checkout', 'பில்லை முடி');
  String get customer => _('Customer', 'வாடிக்கையாளர்');
  String get walkIn => _('Walk-in customer', 'நேரடி வாடிக்கையாளர்');
  String get addCustomer => _('Add customer', 'வாடிக்கையாளரைச் சேர்');
  String get changeCustomer => _('Change', 'மாற்று');
  String get billDiscount => _('Discount (₹)', 'தள்ளுபடி (₹)');
  String get amountReceived => _('Amount received', 'பெற்ற தொகை');
  String get paymentMode => _('Payment mode', 'பணம் செலுத்தும் முறை');
  String get dueAmount => _('Balance due', 'மீதிப் பாக்கி');
  String get needCustomerForCredit => _(
    'Choose a customer to keep a balance.',
    'பாக்கி வைக்க வாடிக்கையாளரைத் தேர்ந்தெடுங்கள்.',
  );
  String get saveBill => _('Save bill', 'பில்லைச் சேமி');
  String get saveAndNext => _('Save & next bill', 'சேமித்து அடுத்த பில்');
  String get saleSaved => _('Bill saved', 'பில் சேமிக்கப்பட்டது');
  String get billNumber => _('Bill no.', 'பில் எண்');
  String get shareBill => _('Share bill', 'பில்லைப் பகிர்');
  String get newBill => _('New bill', 'புதிய பில்');
  String get howToSell => _('How to sell', 'விற்பது எப்படி');
  String get howToSellBody => _(
    '1. Tap a product to add one piece.\n2. Tap the yellow bar at the bottom to take payment.\n3. Serving another customer? Tap "+ New bill". Bills stay open.',
    '1. பொருளைத் தட்டினால் ஒரு துண்டு சேரும்.\n2. பணம் வாங்க கீழே உள்ள மஞ்சள் பட்டையைத் தட்டுங்கள்.\n3. வேறு வாடிக்கையாளரா? "+ புதிய பில்" தட்டுங்கள். பில்கள் திறந்தே இருக்கும்.',
  );
  String get noProductsFound => _(
    'Nothing found. Try another word.',
    'எதுவும் கிடைக்கவில்லை. வேறு வார்த்தையை முயற்சிக்கவும்.',
  );
  String get viewBill => _('View bill', 'பில்லைப் பார்');
  String get changeToReturn => _('Return to give', 'திருப்பித் தர வேண்டியது');
  String get unitPrice => _('Price per unit', 'ஒரு அளவின் விலை');
  String get editLine => _('Edit price', 'விலையைத் திருத்து');
  String get stockLeft => _('left', 'மீதம்');
  String get outOfStock => _('Out of stock', 'இருப்பு இல்லை');
  String get onlyLeft => _('Only', 'மீதம் உள்ளது');
  String get inStock => _('In stock', 'இருப்பில் உள்ளது');
  String get noProducts => _('No products yet', 'இன்னும் பொருட்கள் இல்லை');
  String get noProductsSub => _(
    'Add your cloth items to start selling.',
    'விற்பனையைத் தொடங்க உங்கள் துணிப் பொருட்களைச் சேர்க்கவும்.',
  );
  String get addProductsFirst => _('Add products first', 'முதலில் பொருட்களைச் சேர்');
  String get checkoutEmpty => _('Add at least one item.', 'குறைந்தது ஒரு பொருளைச் சேர்க்கவும்.');
  String get paymentLessThanTotal => _(
    'The received amount is less than the bill total. Choose a customer to keep the balance.',
    'பெற்ற தொகை பில் மொத்தத்தை விட குறைவு. பாக்கி வைக்க வாடிக்கையாளரைத் தேர்ந்தெடுங்கள்.',
  );
  String get saleStockHint => _(
    'Stock will be updated when you save.',
    'சேமிக்கும்போது இருப்பு புதுப்பிக்கப்படும்.',
  );
  String get confirmSale => _('Confirm bill', 'பில்லை உறுதி செய்');
  String get addItem => _('Add item', 'பொருள் சேர்');
  String get cartCount => _('in bill', 'பில்லில்');
  String get continueSelling => _('Continue selling', 'விற்பனையைத் தொடரவும்');

  // Bills -----------------------------------------------------------------
  String get billsTitle => _('Bills', 'பில்கள்');
  String get allBills => _('All', 'அனைத்தும்');
  String get salesLabel => _('Sales', 'விற்பனை');
  String get returnsLabel => _('Returns', 'திருப்பங்கள்');
  String get searchBill => _('Bill no. or customer', 'பில் எண் அல்லது வாடிக்கையாளர்');
  String get billNo => _('Bill no.', 'பில் எண்');
  String get noBills => _('No bills here', 'இங்கே பில்கள் இல்லை');
  String get noBillsSearch => _('No bills match your search.', 'உங்கள் தேடலுக்கு பில்கள் இல்லை.');
  String get saleLabel => _('Sale', 'விற்பனை');
  String get returnLabel => _('Return', 'திருப்பம்');
  String get paidTag => _('Paid', 'செலுத்தப்பட்டது');
  String get partialTag => _('Part paid', 'பகுதி செலுத்தப்பட்டது');
  String get dueTag => _('Balance', 'பாக்கி');
  String get refundedTag => _('Refunded', 'திருப்பித் தரப்பட்டது');
  String get creditTag => _('Credit', 'கடன்');
  String get itemsInBill => _('Items in this bill', 'இந்த பில்லில் உள்ள பொருட்கள்');
  String get paymentHistory => _('Payments', 'பணப் பதிவுகள்');
  String get noPayments => _('No payments recorded', 'பணப் பதிவுகள் இல்லை');
  String get collectPayment => _('Collect payment', 'பணம் வசூலி');
  String get returnThisBill => _('Return items', 'பொருட்களைத் திருப்பு');
  String get shareReceipt => _('Share receipt', 'ரசீதைப் பகிர்');
  String get billDetails => _('Bill details', 'பில் விவரங்கள்');
  String get originalBill => _('Original bill', 'அசல் பில்');
  String get refund => _('Refund', 'பணம் திருப்பம்');
  String get billDate => _('Bill date', 'பில் தேதி');
  String get paymentEntry => _('Payment', 'பணம்');
  String get customerName => _('Customer name', 'வாடிக்கையாளர் பெயர்');
  String get walkInShort => _('Walk-in', 'நேரடி');
  String get billSaved => _('Bill saved', 'பில் சேமிக்கப்பட்டது');

  // Stock -----------------------------------------------------------------
  String get stockTitle => _('Stock', 'இருப்பு');
  String get products => _('Products', 'பொருட்கள்');
  String get lowStockOnly => _('Low stock', 'குறைந்த இருப்பு');
  String get addProduct => _('Add product', 'பொருள் சேர்');
  String get bulkStock => _('Add stock', 'இருப்பு சேர்');
  String get productName => _('Product name', 'பொருளின் பெயர்');
  String get productNameHint =>
      _('e.g. Blue cotton saree', 'எ.கா. நீல பருத்தி சேலை');
  String get itemCode => _('Code / design no.', 'குறியீடு / டிசைன் எண்');
  String get sellingPrice => _('Selling price (₹)', 'விற்பனை விலை (₹)');
  String get buyingPrice => _('Buying price (₹)', 'வாங்கிய விலை (₹)');
  String get lowStockAlert => _('Warn me below', 'இதற்குக் கீழே எச்சரிக்கை');
  String get openingStock => _('Opening stock', 'தொடக்க இருப்பு');
  String get openingStockHint => _(
    'Optional. The stock you already have.',
    'விருப்பம். ஏற்கனவே உள்ள இருப்பு.',
  );
  String get saveProduct => _('Save product', 'பொருளைச் சேமி');
  String get newProduct => _('New product', 'புதிய பொருள்');
  String get editProduct => _('Edit product', 'பொருளைத் திருத்து');
  String get productSaved => _('Product saved', 'பொருள் சேமிக்கப்பட்டது');
  String get stockValue => _('Stock value', 'இருப்பு மதிப்பு');
  String get currentStock => _('Current stock', 'தற்போதைய இருப்பு');
  String get adjustStock => _('Adjust stock', 'இருப்பைச் சரிசெய்');
  String get physicalCount => _('Count you have now', 'இப்போது உள்ள எண்ணிக்கை');
  String get reason => _('Reason', 'காரணம்');
  String get correction => _('Stock correction', 'இருப்பு திருத்தம்');
  String get addStockTitle => _('Add stock', 'இருப்பு சேர்');
  String get stockIn => _('Stock in', 'இருப்பு வரவு');
  String get purchase => _('Purchase', 'கொள்முதல்');
  String get purchases => _('Purchases', 'கொள்முதல்கள்');
  String get supplier => _('Supplier', 'சப்ளையர்');
  String get invoiceNo => _('Invoice no.', 'விலைப்பட்டியல் எண்');
  String get purchaseDate => _('Purchase date', 'கொள்முதல் தேதி');
  String get amountPaid => _('Amount paid now (₹)', 'இப்போது செலுத்திய தொகை (₹)');
  String get balanceToPay => _('Balance to pay', 'செலுத்த வேண்டிய பாக்கி');
  String get entrySaved => _('Stock added', 'இருப்பு சேர்க்கப்பட்டது');
  String get noStockProducts => _('No products yet', 'இன்னும் பொருட்கள் இல்லை');
  String get outOfStockTag => _('Out', 'இல்லை');
  String get lowTag => _('Low', 'குறைவு');
  String get inStockTag => _('Good', 'நல்லது');
  String get movementHistory => _('Stock history', 'இருப்பு வரலாறு');
  String get noMovements => _('No stock movements yet.', 'இன்னும் இருப்பு அசைவுகள் இல்லை.');
  String get adjustment => _('Adjustment', 'சரிசெய்தல்');
  String get sold => _('Sold', 'விற்பனை');
  String get returned => _('Returned', 'திருப்பம்');
  String get purchasedLabel => _('Purchased', 'கொள்முதல்');
  String get opening => _('Opening', 'தொடக்கம்');
  String get stockAdjusted => _('Stock adjusted', 'இருப்பு சரிசெய்யப்பட்டது');
  String get removeProduct => _('Remove product', 'பொருளை நீக்கு');
  String get removeProductSure => _(
    'This product will be hidden from selling. Past bills are kept.',
    'இந்த பொருள் விற்பனையில் இருந்து மறையும். பழைய பில்கள் இருக்கும்.',
  );
  String get productRemoved => _('Product removed', 'பொருள் நீக்கப்பட்டது');
  String get productDetails => _('Product details', 'பொருள் விவரங்கள்');
  String get unitMeterHint => _('Cloth sold by length', 'நீளத்தால் விற்கும் துணி');
  String get unitPieceHint => _('Saree, shirt, ready item', 'சேலை, சட்டை, தயார் பொருள்');
  String get priceBelowCost => _(
    'Selling price is lower than buying price.',
    'விற்பனை விலை வாங்கிய விலையை விட குறைவு.',
  );
  String get currentStockLabel => _('Currently in stock', 'தற்போது இருப்பு');
  String get stockUpdatedFor => _('Updated stock for', 'இருப்பு புதுப்பிக்கப்பட்டது');

  // Bulk stock ------------------------------------------------------------
  String get bulkTitle => _('Add stock', 'இருப்பு சேர்');
  String get bulkSub => _(
    'Enter many products in one go.',
    'பல பொருட்களை ஒரே நேரத்தில் சேர்க்கவும்.',
  );
  String get searchToAdd => _('Search products to add', 'சேர்க்க பொருட்களைத் தேடு');
  String get selectedProducts => _('In this entry', 'இந்த பதிவில்');
  String get totalCost => _('Total cost', 'மொத்த விலை');
  String get saveStockEntry => _('Save stock entry', 'இருப்பைச் சேமி');
  String get stockEntrySaved => _('Stock entry saved', 'இருப்பு பதிவு சேமிக்கப்பட்டது');
  String get enterNewProduct => _('New product', 'புதிய பொருள்');
  String get noRowsYet => _(
    'No products added yet. Search above or create a new product.',
    'இன்னும் பொருட்கள் சேர்க்கப்படவில்லை. மேலே தேடுங்கள் அல்லது புதிய பொருளை உருவாக்குங்கள்.',
  );
  String get rowQty => _('Qty', 'அளவு');
  String get rowCost => _('Cost/unit ₹', 'ஒன்றின் விலை ₹');
  String get cashPurchase => _('Cash purchase (no supplier)', 'ரொக்க கொள்முதல் (சப்ளையர் இல்லை)');
  String get selectSupplier => _('Select supplier', 'சப்ளையரைத் தேர்ந்தெடு');
  String get payNow => _('Pay now (₹)', 'இப்போது செலுத்து (₹)');
  String get supplierOptional => _(
    'Supplier is optional for a cash purchase.',
    'ரொக்க கொள்முதலுக்கு சப்ளையர் விருப்பம்.',
  );
  String get noEntryItems => _('Add at least one product.', 'குறைந்தது ஒரு பொருளைச் சேர்க்கவும்.');
  String get enterQtyError => _('Enter quantity for each product.', 'ஒவ்வொரு பொருளுக்கும் அளவை உள்ளிடுங்கள்.');
  String get addRow => _('Add product', 'பொருள் சேர்');
  String get paidAtPurchase => _('paid at purchase', 'கொள்முதல் நேரத்தில் செலுத்தியது');

  // Returns ---------------------------------------------------------------
  String get returnsTitle => _('Returns', 'திருப்பங்கள்');
  String get chooseBill => _('Choose the original bill', 'அசல் பில்லைத் தேர்ந்தெடுங்கள்');
  String get searchBillHint => _('Bill no. or customer phone', 'பில் எண் அல்லது வாடிக்கையாளர் தொலைபேசி');
  String get noSaleBills => _('No sale bills found.', 'விற்பனை பில்கள் இல்லை.');
  String get selectItemsToReturn => _('Select items to return', 'திருப்பித் தரும் பொருட்களைத் தேர்ந்தெடுங்கள்');
  String get returnQty => _('Return qty', 'திருப்பும் அளவு');
  String get refundMethod => _('Refund method', 'பணம் திருப்பும் முறை');
  String get cashRefund => _('Cash refund', 'ரொக்க பணம் திருப்பம்');
  String get upiRefund => _('UPI refund', 'யுபிஐ பணம் திருப்பம்');
  String get noRefund => _('No refund', 'பணம் திருப்பம் இல்லை');
  String get returnTotal => _('Return total', 'திருப்ப மொத்தம்');
  String get saveReturn => _('Save return', 'திருப்பத்தைச் சேமி');
  String get returnSaved => _('Return saved', 'திருப்பம் சேமிக்கப்பட்டது');
  String get returnSavedSub => _(
    'The items are back in stock.',
    'பொருட்கள் மீண்டும் இருப்பில் சேர்க்கப்பட்டன.',
  );
  String get alreadyReturned => _('Already returned', 'ஏற்கனவே திருப்பப்பட்டது');
  String get maxQty => _('Max', 'அதிகபட்சம்');
  String get returnNote => _('Reason / note', 'காரணம் / குறிப்பு');
  String get originalBillNo => _('Original bill', 'அசல் பில்');
  String get returnDetails => _('Return details', 'திருப்ப விவரங்கள்');
  String get noItemsSelected => _('Choose at least one item to return.', 'குறைந்தது ஒரு பொருளைத் தேர்ந்தெடுங்கள்.');
  String get restockItems => _('Put items back in stock', 'பொருட்களை மீண்டும் இருப்பில் சேர்');
  String get refundToCustomer => _('Refund to customer', 'வாடிக்கையாளருக்கு பணம் திருப்பு');

  // Customers / suppliers ------------------------------------------------
  String get customersTitle => _('Customers', 'வாடிக்கையாளர்கள்');
  String get customerLabel => _('Customer', 'வாடிக்கையாளர்');
  String get addCustomerTitle => _('Add customer', 'வாடிக்கையாளரைச் சேர்');
  String get editCustomer => _('Edit customer', 'வாடிக்கையாளரைத் திருத்து');
  String get customerSaved => _('Customer saved', 'வாடிக்கையாளர் சேமிக்கப்பட்டார்');
  String get outstanding => _('Outstanding', 'பாக்கி');
  String get noOutstanding => _('No balance', 'பாக்கி இல்லை');
  String get totalBills => _('Bills', 'பில்கள்');
  String get collectFromCustomer => _('Collect from customer', 'வாடிக்கையாளரிடம் வசூலி');
  String get amountToCollect => _('Amount to collect', 'வசூலிக்கும் தொகை');
  String get paymentCollected => _('Payment recorded', 'பணம் பதிவு செய்யப்பட்டது');
  String get noCustomers => _('No customers yet', 'இன்னும் வாடிக்கையாளர்கள் இல்லை');
  String get noCustomersSub => _(
    'Add a customer when you keep a balance or want a bill history.',
    'பாக்கி வைக்கும்போது அல்லது பில் வரலாறு தேவைப்படும்போது வாடிக்கையாளரைச் சேர்க்கவும்.',
  );
  String get advance => _('Advance', 'முன்பணம்');
  String get customerSearchHint => _('Name or phone', 'பெயர் அல்லது தொலைபேசி');
  String get suppliersTitle => _('Suppliers', 'சப்ளையர்கள்');
  String get supplierLabel => _('Supplier', 'சப்ளையர்');
  String get suppliers => _('Suppliers', 'சப்ளையர்கள்');
  String get addSupplier => _('Add supplier', 'சப்ளையரைச் சேர்');
  String get editSupplier => _('Edit supplier', 'சப்ளையரைத் திருத்து');
  String get supplierSaved => _('Supplier saved', 'சப்ளையர் சேமிக்கப்பட்டார்');
  String get payable => _('To pay', 'செலுத்த வேண்டியது');
  String get noPayable => _('No balance', 'பாக்கி இல்லை');
  String get totalPurchases => _('Purchases', 'கொள்முதல்கள்');
  String get paySupplier => _('Pay supplier', 'சப்ளையருக்கு செலுத்து');
  String get amountToPay => _('Amount to pay', 'செலுத்த வேண்டிய தொகை');
  String get paymentPaid => _('Payment recorded', 'பணம் பதிவு செய்யப்பட்டது');
  String get noSuppliers => _('No suppliers yet', 'இன்னும் சப்ளையர்கள் இல்லை');
  String get noSuppliersSub => _(
    'Add the shops you buy cloth from to track purchases and dues.',
    'துணி வாங்கும் கடைகளைச் சேர்த்து கொள்முதல் மற்றும் பாக்கியைக் கணக்கிடுங்கள்.',
  );
  String get supplierSearchHint => _('Supplier name or phone', 'சப்ளையர் பெயர் அல்லது தொலைபேசி');
  String get purchaseHistory => _('Purchase history', 'கொள்முதல் வரலாறு');
  String get dueToSupplier => _('Due to supplier', 'சப்ளையருக்கு பாக்கி');
  String get noPhone => _('No phone number', 'தொலைபேசி எண் இல்லை');
  String get call => _('Call', 'அழை');
  String get whatsapp => _('WhatsApp', 'வாட்ஸ்அப்');
  String get customerSince => _('Customer since', 'வாடிக்கையாளர் ஆனது');
  String get supplierSince => _('Supplier since', 'சப்ளையர் ஆனது');
  String get partyDetails => _('Details', 'விவரங்கள்');
  String get noBillsForParty => _('No bills yet.', 'இன்னும் பில்கள் இல்லை.');
  String get noPurchasesForParty => _('No purchases yet.', 'இன்னும் கொள்முதல்கள் இல்லை.');
  String get recentActivity => _('Recent activity', 'சமீபத்திய செயல்கள்');
  String get sendWhatsApp => _('Send on WhatsApp', 'வாட்ஸ்அப்பில் அனுப்பு');
  String get openWhatsAppSoon => _('WhatsApp sharing is available from the bill screen.', 'வாட்ஸ்அப் பகிர்வு பில் திரையில் உள்ளது.');

  // Reports ---------------------------------------------------------------
  String get reportsTitle => _('Reports', 'அறிக்கைகள்');
  String get salesReport => _('Sales report', 'விற்பனை அறிக்கை');
  String get netSales => _('Net sales', 'நிகர விற்பனை');
  String get grossSales => _('Gross sales', 'மொத்த விற்பனை');
  String get returnsValue => _('Returns', 'திருப்பங்கள்');
  String get grossProfit => _('Gross profit', 'மொத்த லாபம்');
  String get stockValueLabel => _('Stock value (cost)', 'இருப்பு மதிப்பு (விலை)');
  String get receivables => _('To collect from customers', 'வாடிக்கையாளர்களிடம் வசூல்');
  String get payables => _('To pay suppliers', 'சப்ளையர்களுக்கு செலுத்த');
  String get topProducts => _('Top products', 'அதிக விற்பனை பொருட்கள்');
  String get noSalesInPeriod => _('No sales in this period.', 'இந்த காலத்தில் விற்பனை இல்லை.');
  String get paymentSplit => _('How customers paid', 'வாடிக்கையாளர் செலுத்திய முறை');
  String get qtySold => _('Qty sold', 'விற்ற அளவு');
  String get revenue => _('Revenue', 'வருவாய்');
  String get shareReport => _('Share report', 'அறிக்கையைப் பகிர்');
  String get reportFor => _('Report for', 'அறிக்கை காலம்');
  String get stockSummary => _('Stock summary', 'இருப்பு சுருக்கம்');
  String get lowStockItems => _('Low stock items', 'குறைந்த இருப்பு பொருட்கள்');
  String get outOfStockItems => _('Out of stock', 'இருப்பு இல்லை');
  String get totalProducts => _('Total products', 'மொத்த பொருட்கள்');
  String get salesCount => _('Bills', 'பில்கள்');
  String get averageBill => _('Average bill', 'சராசரி பில்');
  String get creditSales => _('Credit given', 'கடனாக விற்றது');
  String get totalCollected => _('Collected', 'வசூல்');
  String get profitMargin => _('Margin', 'லாப விகிதம்');
  String get periodToday => _('Today', 'இன்று');
  String get periodWeek => _('Week', 'வாரம்');
  String get periodMonth => _('Month', 'மாதம்');
  String get noStockMovement => _('No stock movement in this period.', 'இந்த காலத்தில் இருப்பு அசைவு இல்லை.');
  String get reportFooter => _('Created with ClothStock', 'ClothStock மூலம் உருவாக்கப்பட்டது');

  // Settings --------------------------------------------------------------
  String get settingsTitle => _('Settings', 'அமைப்புகள்');
  String get shopProfile => _('Shop profile', 'கடை விவரம்');
  String get shopName => _('Shop name', 'கடை பெயர்');
  String get ownerName => _('Owner name', 'உரிமையாளர் பெயர்');
  String get shopPhone => _('Shop phone', 'கடை தொலைபேசி');
  String get shopAddress => _('Shop address', 'கடை முகவரி');
  String get languageLabel => _('Language', 'மொழி');
  String get themeLabel => _('Appearance', 'தோற்றம்');
  String get light => _('Light', 'வெளிச்சம்');
  String get dark => _('Dark', 'இருள்');
  String get system => _('Phone setting', 'தொலைபேசி அமைப்பு');
  String get cloudSync => _('Cloud sync', 'கிளவுட் ஒத்திசைவு');
  String get cloudSyncSub => _(
    'Keep two phones in step with Firebase.',
    'இரண்டு தொலைபேசிகளை Firebase மூலம் ஒத்திசைக்கவும்.',
  );
  String get backup => _('Backup data', 'தரவு காப்பு');
  String get backupSub => _('Save a copy of your shop data.', 'உங்கள் கடை தரவின் நகலைச் சேமிக்கவும்.');
  String get about => _('About ClothStock', 'ClothStock பற்றி');
  String get appVersion => _('App version', 'செயலி பதிப்பு');
  String get dataStoredOnPhone => _(
    'Your bills and stock are stored on this phone first. The app works without internet.',
    'உங்கள் பில்கள் மற்றும் இருப்பு முதலில் இந்த தொலைபேசியில் சேமிக்கப்படும். இணையம் இல்லாமலும் செயலி வேலை செய்யும்.',
  );
  String get clearAllData => _('Clear all data', 'அனைத்து தரவையும் அழி');
  String get clearAllDataSub => _('Remove all local bills, stock and parties.', 'அனைத்து உள்ளூர் பில்கள், இருப்பு மற்றும் நபர்களை நீக்கும்.');
  String get clearDataConfirm => _(
    'This removes all shop data from this phone. It cannot be undone.',
    'இந்த தொலைபேசியில் உள்ள அனைத்து கடை தரவும் நீக்கப்படும். இதை மீட்க முடியாது.',
  );
  String get dataCleared => _('All local data cleared', 'அனைத்து உள்ளூர் தரவும் அழிக்கப்பட்டது');
  String get firebaseNotConfigured => _('Firebase not set up', 'Firebase அமைக்கப்படவில்லை');
  String get firebaseSetupTitle => _('Connect your Firebase project', 'உங்கள் Firebase திட்டத்தை இணைக்கவும்');
  String get firebaseSetupBody => _(
    'ClothStock already has the sync code. To turn it on, run `flutterfire configure` in this project, add the generated firebase_options.dart and google-services.json, then rebuild the app.',
    'ClothStock-ல் ஒத்திசைவு குறியீடு தயாராக உள்ளது. இதை இயக்க, இந்த திட்டத்தில் `flutterfire configure` இயக்கி, உருவாக்கப்பட்ட firebase_options.dart மற்றும் google-services.json சேர்த்து செயலியை மீண்டும் உருவாக்கவும்.',
  );
  String get syncNow => _('Sync now', 'இப்போது ஒத்திசை');
  String get lastSynced => _('Last synced', 'கடைசி ஒத்திசைவு');
  String get neverSynced => _('Not synced yet', 'இன்னும் ஒத்திசைக்கப்படவில்லை');
  String get signedOut => _('Not signed in', 'உள்நுழையவில்லை');
  String get signIn => _('Sign in', 'உள்நுழை');
  String get createAccount => _('Create account', 'கணக்கை உருவாக்கு');
  String get email => _('Email', 'மின்னஞ்சல்');
  String get password => _('Password', 'கடவுச்சொல்');
  String get signOut => _('Sign out', 'வெளியேறு');
  String get syncStatus => _('Sync status', 'ஒத்திசைவு நிலை');
  String get syncing => _('Syncing…', 'ஒத்திசைக்கிறது…');
  String get syncComplete => _('Everything is in sync', 'அனைத்தும் ஒத்திசைந்தது');
  String get syncFailed => _('Sync failed', 'ஒத்திசைவு தோல்வி');
  String get cloudLocalOnly => _('This phone only', 'இந்த தொலைபேசி மட்டும்');
  String get cloudLocalOnlySub => _(
    'Cloud sync is off. All features still work offline.',
    'கிளவுட் ஒத்திசைவு அணைந்துள்ளது. அனைத்து வசதிகளும் இணையம் இல்லாமல் வேலை செய்யும்.',
  );
  String get cloudHowTitle => _('How sync works', 'ஒத்திசைவு எப்படி வேலை செய்கிறது');
  String get cloudHowBody => _(
    'Sign in with the same account on each phone. The newest edit wins, and your phone keeps working when the internet is down.',
    'ஒவ்வொரு தொலைபேசியிலும் ஒரே கணக்கில் உள்நுழையுங்கள். புதிய மாற்றம் வெற்றி பெறும்; இணையம் இல்லாதபோதும் தொலைபேசி வேலை செய்யும்.',
  );
  String get cloudShopNote => _(
    'Use one shop account on the shop phones. Staff accounts can be added later.',
    'கடை தொலைபேசிகளில் ஒரே கடை கணக்கைப் பயன்படுத்துங்கள். பணியாளர் கணக்குகளை பின்னர் சேர்க்கலாம்.',
  );
  String get saveProfile => _('Save shop details', 'கடை விவரங்களைச் சேமி');
  String get profileSaved => _('Shop details saved', 'கடை விவரங்கள் சேமிக்கப்பட்டன');
  String get languageChanged => _('Language changed', 'மொழி மாற்றப்பட்டது');
  String get help => _('Help', 'உதவி');
  String get helpSub => _('Short guide for the shop', 'கடைக்கான சிறு வழிகாட்டி');
  String get aboutSub => _(
    'Simple billing, stock and returns for a cloth shop.',
    'துணிக்கடைக்கான எளிய பில், இருப்பு மற்றும் திருப்பம்.',
  );
  String get currencyLabel => _('Currency', 'நாணயம்');
  String get indianRupee => _('Indian Rupee (₹)', 'இந்திய ரூபாய் (₹)');
  String get dataPrivacy => _('Your data stays yours. No ads, no selling data.', 'உங்கள் தரவு உங்களுடையது. விளம்பரம் இல்லை.');
  String get localFirst => _('Works offline', 'இணையம் இல்லாமல் வேலை செய்யும்');
  String get openSourceNote => _('Made for small cloth shops', 'சிறு துணிக்கடைகளுக்காக உருவாக்கப்பட்டது');
  String get backupTitle => _('Backup & restore', 'காப்பு & மீட்பு');
  String get backupNote => _(
    'Export a JSON copy of all shop data. Keep it in Drive or send it to yourself.',
    'அனைத்து கடை தரவின் JSON நகலை ஏற்றுமதி செய்யுங்கள். Drive-ல் வைக்கவும் அல்லது உங்களுக்கே அனுப்பவும்.',
  );
  String get exportData => _('Export backup', 'காப்பு ஏற்றுமதி');
  String get importData => _('Restore backup', 'காப்பு மீட்பு');
  String get backupExported => _('Backup file ready', 'காப்பு கோப்பு தயார்');
  String get backupImported => _('Backup restored', 'காப்பு மீட்கப்பட்டது');
  String get backupFailed => _('Backup failed', 'காப்பு தோல்வி');
  String get restoreConfirm => _(
    'This will replace shop data on this phone with the backup. Continue?',
    'இந்த தொலைபேசியின் கடை தரவு காப்பு தரவால் மாற்றப்படும். தொடரவா?',
  );
  String get noBackupFile => _('No file chosen', 'கோப்பு தேர்ந்தெடுக்கப்படவில்லை');

  // Helpers ---------------------------------------------------------------
  String greeting(int hour) {
    if (hour < 12) return goodMorning;
    if (hour < 17) return goodAfternoon;
    return goodEvening;
  }

  String itemCount(int n) => ta ? '$n பொருட்கள்' : '$n ${n == 1 ? 'item' : 'items'}';
  String billCount(int n) => ta ? '$n பில்கள்' : '$n ${n == 1 ? 'bill' : 'bills'}';
  String productCount(int n) => ta ? '$n பொருட்கள்' : '$n ${n == 1 ? 'product' : 'products'}';
  String qtyLeft(String qty, String unit) => ta ? '$qty $unit மீதம்' : '$qty $unit left';
  String onlyLeftText(String qty, String unit) => ta ? 'மீதம் $qty $unit' : 'Only $qty $unit left';
  String dueFrom(String name) => ta ? '$name-இடம் பாக்கி' : 'Due from $name';
  String paidTo(String name) => ta ? '$name-க்கு செலுத்தியது' : 'Paid to $name';
  String addedToBill(String name) => ta ? '$name பில்லில் சேர்க்கப்பட்டது' : '$name added to bill';
  String stockEntryFor(int n) => ta ? '$n பொருட்களுக்கு இருப்பு சேர்க்கப்பட்டது' : 'Stock added for $n ${n == 1 ? 'product' : 'products'}';
  String refundAmount(String amount) => ta ? '$amount திருப்பம்' : '$amount refunded';
  String collectedAmount(String amount) => ta ? '$amount வசூல்' : '$amount collected';
  String periodLabel(String from, String to) => '$from – $to';
  String lowStockItemsCount(int n) => ta ? '$n பொருட்கள் குறைவு' : '$n ${n == 1 ? 'item' : 'items'} low';
  String billShareText({
    required String shopName,
    required String billNo,
    required String date,
    required String items,
    required String total,
    required String paid,
    required String due,
  }) {
    final b = StringBuffer();
    b.writeln(shopName);
    b.writeln('${ta ? 'பில்' : 'Bill'} $billNo · $date');
    b.writeln('----------------');
    b.write(items);
    b.writeln('----------------');
    b.writeln('${ta ? 'மொத்தம்' : 'Total'}: $total');
    b.writeln('${ta ? 'செலுத்தியது' : 'Paid'}: $paid');
    if (due != '₹0') b.writeln('${ta ? 'பாக்கி' : 'Balance'}: $due');
    b.writeln();
    b.write(ta ? 'நன்றி! மீண்டும் வாருங்கள்.' : 'Thank you. Please visit again.');
    return b.toString();
  }
}

extension LContext on BuildContext {
  L get l => L(Localizations.localeOf(this).languageCode == 'ta');
}
