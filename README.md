# Mini Shop - a small e-commerce project

مشروع فلاتر صغير لمتجر إلكتروني مصغّر.

الهدف من الفولدر ده إنه يوفّر عليك الحاجات الميكانيكية:

- الهيكل بتاع الفولدرات
- الثيم والتصميم
- الخمس شاشات كـ `UI`
- شاشة `Products` كاملة كنموذج تنسخ منه

والباقي انت اللي تكتبه. مشروع مكمّل من أول مرة = مشروع مش بتاعك.

---

## ١) شغّل المشروع الأول
مبدئياً المشروع ده شغال علي موبايلات أندرويد فقط

عشان تولّدها، افتح تيرمنال جوه فولدر `mini_shop` واكتب:

```
flutter create .
flutter pub get
flutter run
```

- `flutter create .` بيقرأ `pubspec.yaml` ويضيف الفولدرات الناقصة
- مش هيمسح حاجة انت كاتبها في `lib/`
- لو ظهرت رسالة عن اسم المشروع، خليه `mini_shop`

**ملحوظة**: الصور بتيجي من لينكات متاخدة في بحث جوجل ، فمحتاج نت شغال عشان تظهر.

---

## ٢) خريطة الفولدرات

```
lib/
  main.dart                  نقطة البداية: بيعمل MaterialApp ويفتح ProductsView
  core/
    theme/app_colors.dart    كل الألوان
    theme/app_spacing.dart   سلّم المسافات
    theme/app_theme.dart     ثيم Material 3
    result/result.dart       Result<T> - نجاح أو رسالة خطأ
    utils/price_format.dart  تنسيق السعر في مكان واحد
  data/
    models/product.dart      الموديل + fromJson
    data_sources/            product_data_source.dart (الواجهة) + mock
    repositories/            product_repository.dart (الواجهة) + mock
  ui/
    widgets/                 تصميم مشترك: زر، تكست فيلد، كارت منتج، حالات
    products/                View + ViewModel  ← النموذج الكامل
    product_details/         View بس
    cart/                    View بس
    checkout/                View بس
    login/                   View بس
```

**القاعدة اللي بتحكم كل ده**

- `ui` بتتكلم مع `ViewModel` بس
- `ViewModel` بيتكلم مع `Repository` بس
- `Repository` بيتكلم مع `DataSource` بس
- مفيش حاجة فوق بتعرف اللي تحت منها إزاي بيشتغل

---

## ٣) إيه اللي خلص فعلاً

1. الثيم كامل: ألوان، خطوط، مسافات
2. `AppButton` و `AppTextField` و `ProductCard`
3. `LoadingView` و `ErrorView` و `EmptyView` - هتستخدمهم في كل شاشة
4. `Product` موديل + `fromJson`
5. `MockProductDataSource`: ١٠ منتجات، فيه تأخير صناعي زي النت
6. `ProductRepository` كواجهة + `MockProductRepository` بيرجّع `Result`
7. `ProductsViewModel`: بيدير `isLoading` و `errorMessage` و `products` و `isEmpty`
8. `ProductsView` متوصلة بالكامل: تحميل → خطأ → فاضي → بيانات
9. التنقل بين الخمس شاشات شغال، عشان تشوف الشكل

**فيه زرار اسمه "اختبر حالة الخطأ" تحت شاشة المنتجات**

- بيخلي الطلب اللي بعده يفشل
- عشان تشوف `ErrorView` بعينك
- امسحه بعد ما تخلص

---

## ٤) إيه اللي انت هتعمله

### `Login`
- `AuthRepository` + `MockAuthRepository`
- `LoginViewModel` فيه `isLoading` و `errorMessage`
- تخزين التوكن: `shared_preferences` أو `flutter_secure_storage`
- التحقق من الفورم قبل ما تبعت

### `Product details`
- عدّل `Product` وزوّد `description`
- سؤال تصميمي: الشاشة دي محتاجة `ViewModel` ولا `setState` كفاية؟
- "ضيف للسلة" يروح للـ `CartRepository`

### `Cart`
- `CartItem { Product product; int quantity; }`
- `CartRepository` محلي، مش `API`
- `CartViewModel` بيحسب الإجمالي الفرعي
- شيل الليستة التجريبية اللي في `cart_view.dart`

### `Checkout`
- `CheckoutViewModel`: إجمالي فرعي، خصم، شحن، إجمالي
- قواعد الكوبون كدوال نقية في `Domain` عشان تتست
- تحقق من العنوان
- حالة "بينفذ الطلب" وبعدها نجاح

### الحاجات المشتركة
- `CartRepository` لازم `ChangeNotifier` أو أي طريقة تسمع منها التغيير
- عدد السلة في `AppBar` بيقرأ منه

---

## ٥) خريطة الـ ٧ عناصر المطلوبة

### ١. `Folder structure`
- القسم ٢ فوق
- وانت هتضيف: `data/repositories/auth_repository.dart` و `cart_repository.dart` و `core/domain/` لقواعد الكوبون

### ٢. `Architecture diagram`
- ارسمها بثلاث طبقات بس:

```
View  →  ViewModel  →  Repository  →  DataSource
```

- وكل سهم اكتب جنبه إيه اللي بيعدي: بيانات، ولا `Result`، ولا حدث
- `Domain` تحطها جنب `ViewModel` وتقول مين بينادي عليها

### ٣. `Responsibility of each layer`
- `View`: ترسم وتبعت أحداث بس. مفيش `if` على بيانات ولا حساب
- `ViewModel`: الحالة، والتحميل، والتحويل لشكل الشاشة
- `Repository`: يقرر مصدر البيانات ويحوّل الأخطاء لـ `Result`
- `DataSource`: التفاصيل التقنية (شبكة، ملف، تخزين محلي)
- `Domain`: قواعد الشغل اللي مش بتاعة شاشة معينة

### ٤. `Why MVVM`
- لأن الشاشات عندك كلها "بيانات + حالة تحميل + خطأ"
- `MVVM` بيفصل الحالة عن الرسم، فتختبر الحالة من غير `Widget`
- و`ChangeNotifier` موجود في فلاتر نفسه، مش محتاج باكدج

### ٥. `Which features have a Domain layer`
- **فيهم**: حساب السلة والكوبون والإجمالي
- **مش فيهم**: `Login` و `Products list`
- السبب: الأول فيهم قواعد بتتغير (خصم، حد أقصى، شحن) وتستاهل تست
- التاني شغلته نقل بيانات بس

### ٦. `One example of dependency inversion`
- `ProductsViewModel` بياخد `ProductRepository` في الكونستركتور
- مش بيعمل `new MockProductRepository()`
- والدليل: `products_view.dart` هي المكان الوحيد اللي بيعرف الـ `mock`
- تغييره لـ `API` = تغيير سطرين في مكان واحد

### ٧. `One thing intentionally NOT abstracted`
- `formatPrice` في `core/utils`
- دالة واحدة صغيرة، مش واجهة ولا كلاس
- لو عملتلها `Formatter` و `Interface` هتكون طبقة بلا سبب
- ونفس الكلام على `AppSpacing`: ثوابت، مش نظام

---

## ٦) قبل ما تسلّم

- `flutter analyze` لازم يطلع نضيف
- اكتب تيست واحد على الأقل لحساب الكوبون، في `test/`
- شيل زرار "اختبر حالة الخطأ" والليستة التجريبية من السلة
- اتأكد إن كل شاشة ليها `loading` و `error` و `empty` لو بتجيب بيانات

---

## ٧) نصايح للكود

- `ChangeNotifier` + `ListenableBuilder` كفاية، من غير أي باكدج إدارة حالة
- `setState` عادي للشاشات اللي مفيهاش منطق، زي الكمية في `Details`
- أي حساب بتتست = مكانه `Domain` مش جوه `Widget`
- سيب التعليقات الإنجليزية زي ما هي، والشرح العربي هنا في الملف ده
- قواعد `const` متطفية في `analysis_options.yaml` عشان ميتعبكش من أول يوم
- رجّعها `true` بعدين لما الكود يشتغل، بتوفر إعادة بناء
