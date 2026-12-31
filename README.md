# ps4-android-apk-launcher

[![CI](https://img.shields.io/github/actions/workflow/status/rayanchabani1/ps4-android-apk-launcher/pack-lint.yml?branch=main&label=pack-lint)](https://github.com/rayanchabani1/ps4-android-apk-launcher/actions)
![Target](https://img.shields.io/badge/Target-PS4%20Slim%20CUH--2016B-1f6feb)
![Payload](https://img.shields.io/badge/Payload-APK%20%2B%20OBB-2ea043)

أداة منظمة لتجهيز، فهرسة، والتحقق من سلامة حزم **APK + OBB** الموجهة للتشغيل داخل بيئة **Android TV 13** على أجهزة **PS4** (المرجع: `PS4 Slim CUH-2016B` — Firmware `13.52` / `GoldHEN v2.4b19.3`).

## كيف يعمل التطبيق (المشروع)
1. تضع ملف `app.apk` (والمجلد `OBB` المطابق لاسم الحزمة إن وُجد) داخل `android-payloads/`.
2. يشغّل `scripts/build-pack.sh` فحصاً ويولّد `manifest.json` متضمناً الحجم وبصمة `SHA-256` لكل حزمة.
3. يتحقق `scripts/verify-pack.sh` من وجود الملفات والمجلدات ومطابقة `SHA-256` قبل أي نقل.
4. تنقل الحزمة إلى التخزين الخارجي أو عبر FTP / `rayanhub` ثم تثبّتها داخل بيئة **Android 13** على الجهاز.

## الحقيقة التقنية والحدود
- نظام PS4 لا يشغّل ملفات `.apk` مباشرة كـ `FPKG` أصلي تلقائياً.
- هذا المستودع لا يدمج نظام أندرويد كاملاً داخل كل حزمة؛ يعتمد على بيئة مضيفة مهيأة مسبقاً.
- الألعاب الأونلاين أو ذات الحماية الصارمة أو غير المتوافقة مع المعمارية/تعريفات الرسوميات قد تفشل حتى مع صحة `SHA-256`.

## خريطة كل ملف في المستودع
| الملف / المسار | وظيفته | يرفع إلى Git؟ |
| :--- | :--- | :--- |
| `.gitignore` | يستبعد `.apk`، `.obb`، `manifest.json`، والملفات المؤقتة `.tmp` | نعم |
| `README.md` | توثيق المشروع، آلية العمل، القيود، وخريطة الملفات | نعم |
| `scripts/build-pack.sh` | مسح الحمولات وتوليد `manifest.json` مع `SHA-256` | نعم |
| `scripts/verify-pack.sh` | التحقق من صحة JSON ووجود `APK`/`OBB` وتطابق `SHA-256` | نعم |
| `.github/workflows/pack-lint.yml` | فحص صياغة `bash` وتشغيل `dry-run` تلقائي في GitHub Actions | نعم |
| `android-payloads/` | مجلد محلي لحفظ `app.apk` ومجلد `OBB` المطابق (فارغ/متجاهل في Git) | لا (محتواه مستبعد) |
| `manifest.json` | فهرس ناتج محلياً أثناء التجهيز يربط الحزم بـ `SHA-256` | لا (مستبعد) |

## الروابط
- المستودع: https://github.com/rayanchabani1/ps4-android-apk-launcher
- الواجهة: https://rayanchabani1.github.io/rayanhub/
