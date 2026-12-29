# البداية — SHADOW INK / Windows + Antigravity

هذا Toolkit مستقل، وليس اللعبة. نزّل فرع المراجعة ZIP من GitHub وفكّه إلى مجلد مستقل مثل D:\SHADOW-INK-ENGINEERING-TOOLKIT (ليس D:\SHADOW-INK). افتح PowerShell داخل المجلد. لا تستخدم صلاحيات Administrator، ولا تغيّر ExecutionPolicy للنظام. إن منع Windows السكربت راجع الملف ومصدره قبل تشغيله؛ لا تتجاوز سياسات الجهاز.

## 1. فحص فقط (لا تنزيل أو تثبيت)
```powershell
.\VERIFY.ps1
.\INSTALL.ps1
```
المخرجات DETECTED / NOT_DETECTED هي جرد مسارات وليس تحقق توافق. لو Godot portable غير موجود في PATH مرر مسار exe فعليًا:
```powershell
.\VERIFY.ps1 -ToolPaths @{godot='D:\Tools\Godot\Godot.exe'}
```
لا تثبّت نسخًا بديلة لمجرد عدم اكتشافها؛ راجع المسارات والتوافق أولًا. Inventory يفحص Windows وRAM ومساحة D/C وGPU المعلنة ومسارات الأدوات الشائعة. لا ينفذ الأدوات نفسها.

## 2. ترتيب الأولوية
P0: Godot standard المطابق للمشروع + Git الموجود + Antigravity. اختبر Vulkan / OpenGL؛ Native editor بسيط لا يعني أداء اللعبة. P1: JDK17 + Android CLI + platform-tools + قوالب المحرك المطابقة للتصدير مبكرًا عند الإذن. الهاتف الحقيقي بديل المحاكي. P2: Krita لو 4GB متاحة للمهمة؛ Blender مؤجل لأن 7GB أقل من الحد المبلغ 8GB. P3: Audacity/Inkscape/Material Maker عند الحاجة وبعد مراجعة المصدر. P4: MCP غير مطلوب؛ Native Godot CLI أخف. لا حساب جديد ولا خطة مدفوعة.

## 3. تثبيت Portable اختياري، بعد الموافقة وحدها
السكريبت يكتشف الأداة أولًا؛ لا يقوم بأي تنزيل عبر الإنترنت. نزّل النسخة ZIP الرسمية عند الموافقة، راجع مطابقة الإصدار/الرخصة، واحصل على SHA256 الرسمي (إذا لا يتوفر فالتثبيت عبر هذا السكربت BLOCKED). مثال بعد تعديل المسار والبصمة (لا تنسخ placeholder حرفيًا):
```powershell
.\INSTALL.ps1 -Apply -PackageId godot -ArchivePath 'D:\Downloads\godot.zip' -ExpectedSha256 '<official-64-hex-sha256>'
```
يطالبك بتأكيد مستقل. يفك ZIP فقط في مجلد tools داخل الـToolkit بلا تنفيذ ملفات ولا تحديث PATH أو تسجيل النظام، ويرفض overwrite أو zip traversal/path links. الأداة المكتشفة تُتخطى. الأدوات غير المؤهلة للـZIP الآمن تظهر كرابط يدوي فقط. Android SDK terms تُقرأ وتُقبل يدويًا عند الحاجة؛ لا تمرر --accept-package-agreements.

## 4. مهارات Antigravity
بعد مراجعة ملف SKILL.md، يمكنك تفعيل **داخل مجلد الـToolkit فقط** مهارات مختارة:
```powershell
.\INSTALL.ps1 -Apply -SkillNames si-android-first,si-touch-ink-gesture,si-mobile-shader-budget
```
يطلب تأكيدًا، ينسخ النص فقط بدون overwrite إلى .agents\skills. افتح الـToolkit في Antigravity، تحقق من ظهور مهارة عبر /si-android-first أو /agy-customizations حسب الإصدار. لجعلها تعمل داخل مشروع اللعبة، بعد إذن مستقل انسخ فقط الملفات المختارة إلى D:\SHADOW-INK\.agents\skills\<skill>\SKILL.md، وأضف القواعد المطلوبة دون استبدال AGENTS.md الموجود. لا تنسخ الأرشيف الكامل أو مئات المراجع. لا تفعّل MCP ولا plugins تلقائيًا.

Codex: format-level .agents/skills candidate; Claude Code: .claude/skills candidate; تحقق من الإصدار الفعلي. Carbon/Neon ليسا جزءًا من تثبيت الأدوات؛ الوصول يعتمد على خطتك، والتفويض ليس مفترضًا.

## 5. بعد الموافقة على البناء فقط
أرسل إلى Antigravity: اقرأ AGENTS.md وDESIGN/canon.md وBUILD-PLAN/approved-plan.md والسجل الموحد؛ نفّذ Master Build Prompt على مسار اللعبة بإذن منفصل، ابدأ بإصلاح التشغيل وفحص الموارد والتوافق؛ لا تغيّر القصة ولا المراحل المعتمدة بصمت. أرسل تقرير الفحص قبل أي تنزيل. لا تدّعِ APK صالحًا أو أداءً متحققًا من دون هاتف.

## 6. الاختبارات والتكاليف
Godot 4.8 يدعم Setup Android Build عبر واجهة تفاعلية؛ إذا كان المحرك أقدم فراجع وثائقه المطابقة. لا Android Studio emulator. التصدير المحلي للتجربة لا يعني أن نشر Google Play أو iOS مجاني. iOS/macOS/Xcode والتوقيع خارج نطاق الحزمة. لا تدفع رسومًا أو تمنح صلاحيات جديدة.
