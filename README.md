# Mini Shop

مشروع فلاتر صغير لمشروع المادة: متجر إلكتروني مصغّر.

مفيش باك إند. كل البيانات `mock` جوه التطبيق، و ده مقصود: الدرجة في القرارات المعمارية، مش في الـ API.

---

## ١) تشغيل المشروع

```
flutter pub get
flutter run
```

- `pubspec.lock` مش موجود في الريبو أول مرة، `flutter pub get` هو اللي بيعمله.
- لو ظهرت مشكلة في المحاكي جرّب:

```
flutter run --no-enable-impeller
```

---

## ٢) الفكرة المعمارية

المشروع مقسوم بـ `MVVM`، و الاتجاه واحد في اتجاه واحد بس:

```
View  →  ViewModel  →  Repository  →  DataSource
```

- **View**: ويدجتس بس. بترسم و بتقرأ من الـ ViewModel، مش بتعرف حاجة عن البيانات.
- **ViewModel**: الحالة و المنطق بتاع الشاشة. بياخد الـ Repository من بره.
- **Repository**: واجهة (`abstract`) بتقول ايه المتاح، و التنفيذ الـ mock جنبها.
- **DataSource**: المصدر الخام. دلوقتي mock، بكرة API.

القاعدة اللي ماشية على كل الشاشات: مفيش `View` بيتكلم مع `Repository` على طول.

---

## ٣) خريطة الفولدرات

```
lib/
  main.dart                     نقطة البداية + _StartGate (يشوف التوكن المحفوظ)
  core/
    result/result.dart          Result<T>: نجاح أو رسالة خطأ
    theme/app_colors.dart       كل الألوان
    theme/app_spacing.dart      سلّم المسافات
    theme/app_theme.dart        ثيم Material 3
    utils/price_format.dart     تنسيق السعر في مكان واحد
  data/
    models/product.dart         الموديل + fromJson
    models/cart_item.dart       منتج + كمية
    data_sources/               الواجهة + التنفيذ الـ mock
    repositories/               الواجهات + التنفيذ الـ mock
  domain/
    coupon.dart                 أنواع الكوبونات
    cart_calculator.dart        حساب الإجمالي و الخصم
  ui/
    login/                      شاشة الدخول
    products/                   قائمة المنتجات + بحث + فلترة + ترتيب
    product_details/            تفاصيل المنتج
    cart/                       السلة + الكوبون
    checkout/                   إتمام الطلب
    profile/                    الحساب + تسجيل الخروج
    widgets/                    أزرار و حقول و كارد المنتج المشتركة
test/
  cart_calculator_test.dart     منطق الفلوس و الكوبونات
  products_view_model_test.dart البحث و الفلترة و الترتيب
```

ليه `core` فيه `price_format`؟ لأنه مستخدم في الداتا (`coupon.dart` بيطبع الحد الأدنى) و في الـ `UI` مع بعض، فمكانه في النص.

---

## ٤) الـ SOLID فين بالظبط

**S - Single Responsibility**

كل كلاس بيسأل سؤال واحد. `coupon.dart` بيعرف يعني ايه خصم، `cart_calculator.dart` بيجمع و يقرب فلوس، `cart_view_model.dart` بيمسك حالة السلة.

**O - Open/Closed**

`cart_calculator.dart` مش فيه ولا `switch` ولا `if` على نوع الكوبون. بينده `coupon.decide(subtotal)` و خلاص.
كوبون جديد = كلاس جديد في `coupon.dart`، و الكالكوليتور ما بيتلمسش.
`test/cart_calculator_test.dart` فيه كوبون متعرّف جوه التيست نفسه و بيعدي من غير أي تعديل في الكالكوليتور.

**L - Liskov Substitution**

`decide()` في الـ `abstract class` هو الطريق الوحيد للخصم، و هو اللي بيفحص الحد الأدنى و بيمنع خصم سالب أو أكبر من السلة.
يعني أي `Coupon` ينفع يتحط مكان أي `Coupon` تاني من غير مفاجآت.

**I - Interface Segregation**

`auth_login.dart` فيه `login` بس، و `auth_session.dart` فيه `getToken` و `getSavedEmail` و `logout`.
`LoginViewModel` بياخد `AuthLogin`، و `ProfileViewModel` و `_StartGate` بياخدوا `AuthSession`. محدش بياخد ميثود مش بيستخدمها.

**D - Dependency Inversion**

الـ ViewModel بياخد واجهة مش كلاس. `ProductsViewModel(ProductRepository)`، `LoginViewModel(AuthLogin)`، `ProfileViewModel(AuthSession)`.
الكلاس الحقيقي (`MockAuthRepository`، `MockProductRepository`) بيتختار في `main.dart` و في الـ Views.

---

## ٥) الكوبونات

| الكود | النوع | الشرط |
|---|---|---|
| `SAVE10` | نسبة 10% | مفيش |
| `WELCOME26` | نسبة 25% بحد أقصى 300 | مفيش |
| `FLAT50` | 50 جنيه | السلة 500 أو أكتر |
| `EXPIRED15` | منتهي | بيترفض |

أي كود تاني بيرجع `That coupon code is not valid.`

---

## ٦) التيستات

```
flutter test
flutter analyze
```

التيستات بتغطي حساب الفلوس، الكوبونات، البحث، الفلترة، الترتيب، و حالة الخطأ.

---

## ٧) ايه يترفع على Git و ايه لأ

**يترفع**

- `lib/` و `test/`
- `pubspec.yaml` و `pubspec.lock`
- `analysis_options.yaml`
- `android/` و باقي المنصات
- `README.md`

**مايترفعش**

- `build/`
- `.dart_tool/`
- `.idea/`

السبب: `pubspec.lock` بيتقفل نسخ الباكدجات، و في تطبيق (مش library) لازم يتقفل عشان كل الناس تشتغل على نفس النسخ. `analysis_options.yaml` هو قواعد الـ linter، لازم يبقى مع الكود.

---

## ٨) لو الدكتور سألك

> "المشروع مقسوم MVVM، و الـ View مش بتعرف حاجة عن مصدر البيانات. الكوبون بقى abstract و كل نوع بيحسب الخصم بتاعه بنفسه، فالكالكوليتور مش عارف أنواع الكوبونات أصلاً. و واجهة الأوث اتقسمت لـ login و session عشان كل ViewModel ياخد اللي بيستخدمه بس."
