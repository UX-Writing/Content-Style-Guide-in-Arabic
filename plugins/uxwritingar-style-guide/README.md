# Arabic Content Style Guide

Write and review Arabic interface copy with Claude, following the open-source [Arabic Content Style Guide](https://csg.uxwritingar.com) (دليل أسلوب كتابة المحتوى بالعربية).

## What it does

The plugin adds one skill, `arabic-ux-writing`. Claude uses it when you ask for Arabic UX writing or microcopy for a website, mobile app, dashboard or chat interface, or when you ask it to review existing Arabic copy. The skill covers:

- Voice and tone for positive, neutral and negative moments.
- Buttons, links, headings, error, confirmation and success messages, empty states, placeholders and helper text.
- Numbers, dates, times, currencies, units and punctuation in Arabic.
- Accessibility: alt text, field labels and links that make sense on their own.
- The guide's word list and a checklist to run before you hand over copy.

## Commands

- `/review-arabic`: paste Arabic copy after the command. Claude lists each issue with the guide rule it breaks and a suggested rewrite, then gives the full corrected text.
- `/write-arabic`: describe the element or screen you need, such as an error message for an empty email field. Claude writes the copy, offers alternatives for the main element and explains the rules it followed.

You can also just ask in plain words; the skill works without the commands.

When Claude reviews copy, it names the rule the original text breaks and suggests a replacement. The full guide ships with the skill in `skills/arabic-ux-writing/references/`, so Claude can read any page when a rule needs more detail.

## Example prompts

- "اكتب رسالة خطأ عربية لحقل البريد الإلكتروني عندما يكون فارغًا."
- "راجع نصوص شاشة التسجيل هذه حسب دليل أسلوب كتابة المحتوى بالعربية."
- "Write Arabic button labels for a checkout flow."

## Privacy and behavior

The plugin contains Markdown files only. It runs no scripts, hooks or servers, sends no data anywhere and needs no account or API key.

## Source and license

The guide is maintained at [UX-Writing/Content-Style-Guide-in-Arabic](https://github.com/UX-Writing/Content-Style-Guide-in-Arabic) and is based on the [Product Language Framework](https://github.com/quinnkeast/product-language-framework). Copyright © 2022–2026 UX Writing بالعربية, released under the MIT license, see [LICENSE](LICENSE). Notices for the work it builds on are in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).

---

## بالعربية

إضافة تساعد Claude على كتابة نصوص الواجهات العربية ومراجعتها حسب [دليل أسلوب كتابة المحتوى بالعربية](https://csg.uxwritingar.com)، وهو دليل مفتوح المصدر.

تضيف الإضافة مهارة واحدة اسمها `arabic-ux-writing`، يستخدمها Claude عندما تطلب كتابة نص لواجهة موقع أو تطبيق أو لوحة تحكم، أو مراجعة نص موجود. تشمل المهارة الصوت والنبرة، والأزرار والعناوين ورسائل الخطأ والتأكيد والنجاح، والأرقام والتواريخ والوقت، وإمكانية الوصول، وقائمة الكلمات، وقائمة فحص قبل التسليم. وعند المراجعة يذكر Claude القاعدة التي خالفها النص ثم يقترح البديل.

وتضيف الإضافة أمرين:

- `/review-arabic`: الصق النص العربي بعد الأمر، فيعرض Claude الملاحظات مع القاعدة التي خالفها كل عنصر والصياغة المقترحة، ثم النص كاملًا بعد التعديل.
- `/write-arabic`: صف العنصر أو الشاشة التي تحتاجها، فيكتب Claude النص حسب قواعد الدليل، مع بدائل وسبب الاختيار.

صفحات الدليل كاملة موجودة داخل الإضافة، ولا تشغّل الإضافة أي برامج ولا ترسل أي بيانات.
