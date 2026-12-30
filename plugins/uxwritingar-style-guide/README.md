# Arabic Content Style Guide

Write and review Arabic interface copy with Claude, following the open-source [Arabic Content Style Guide](https://csg.uxwritingar.com) (دليل أسلوب كتابة المحتوى بالعربية).

الشرح بالعربية في النصف الثاني من هذه الصفحة.

## Try it now

Copy one of these into a new conversation. You don't need any text of your own.

**1. Review copy that has problems**

```
راجع نصوص هذه الواجهة حسب دليل أسلوب كتابة المحتوى بالعربية:
رسالة خطأ: فشل حفظ التغييرات.
رسالة تأكيد: تجاهل؟ الأزرار: نعم / لا
رسالة الدفع: لقد أدخلت بطاقة مرفوضة
```

The guide leads to rewrites like these; the exact wording can vary:

| Before | After |
| --- | --- |
| فشل حفظ التغييرات. | عذرًا، تعذر علينا حفظ التغييرات. هل تريد المحاولة مرة أخرى؟ |
| تجاهل؟ (نعم / لا) | هل تريد تجاهل التغييرات غير المحفوظة؟ (إلغاء / تجاهل) |
| لقد أدخلت بطاقة مرفوضة | تم رفض هذه البطاقة. يُرجى استخدام بطاقة أخرى |

**2. Write a new message**

```
اكتب رسالة تأكيد عربية قبل حذف الحساب نهائيًا، مع نص الزرين.
```

**3. Translate interface text**

```
Translate these labels into Arabic for a shopping app: Sign in, Forgot password?, Add to cart, Your cart is empty.
```

## When to use it

- You are designing a screen and need Arabic text for its buttons, fields and messages.
- You have Arabic copy and want to check it before release.
- You are adding Arabic strings to an app's code or translation files.
- You are choosing between two Arabic terms, or a format for a number, date or time.

Claude can use the guide on its own when your request is about Arabic interface copy. To make this more consistent in ongoing work, add this sentence to your project's instructions:

```
Use the arabic-ux-writing skill whenever you write or edit Arabic interface text.
```

## Commands

Type `/` in the message box, then the command's name, and select it from the menu.

- `review-arabic`: paste Arabic copy after the command. Claude lists each issue with the guide rule it breaks and a suggested rewrite, then gives the full corrected text.
- `write-arabic`: describe the element or screen you need. Claude writes the copy, offers alternatives for the main element and explains the rules it followed.

In Cowork and Claude Code you can also type the full name, such as `/uxwritingar-style-guide:review-arabic`. Run either command with nothing after it to get an example to try.

## What the guide covers

- Voice and tone for positive, neutral and negative moments.
- Buttons, links, headings, error, confirmation and success messages, empty states, placeholders and helper text.
- Numbers, dates, times, currencies, units and punctuation in Arabic.
- Accessibility: alt text, field labels and links that make sense on their own.
- A word list, an Arabic and English glossary of interface terms, and a checklist to run before you hand over copy.

The full guide ships with the skill in `skills/arabic-ux-writing/references/`, so Claude can read any page when a rule needs more detail.

## Privacy and behavior

The plugin contains Markdown files only. It runs no scripts, hooks or servers, sends no data anywhere and needs no account or API key.

## Source and license

The guide is maintained at [UX-Writing/Content-Style-Guide-in-Arabic](https://github.com/UX-Writing/Content-Style-Guide-in-Arabic) and is based on the [Product Language Framework](https://github.com/quinnkeast/product-language-framework). Copyright © 2022–2026 UX Writing بالعربية, released under the MIT license, see [LICENSE](LICENSE). Notices for the work it builds on are in [NOTICE](NOTICE).

---

## بالعربية

إضافة تساعد Claude على كتابة نصوص الواجهات العربية ومراجعتها حسب [دليل أسلوب كتابة المحتوى بالعربية](https://csg.uxwritingar.com)، وهو دليل مفتوح المصدر.

### جرّبها الآن

انسخ أحد الأمثلة الثلاثة في قسم Try it now أعلاه إلى محادثة جديدة. المثال الأول يراجع نصوصًا فيها مشكلات، والثاني يكتب رسالة جديدة، والثالث يترجم نصوص واجهة من الإنجليزية.

### متى تستخدمها

- تصمّم شاشة وتحتاج إلى نصوص أزرارها وحقولها ورسائلها.
- لديك نصوص عربية وتريد مراجعتها قبل الإطلاق.
- تضيف نصوصًا عربية إلى كود التطبيق أو ملفات الترجمة.
- تختار بين مصطلحين، أو تبحث عن الصيغة المناسبة لرقم أو تاريخ أو وقت.

يستطيع Claude استخدام الدليل من تلقاء نفسه عندما يخص طلبك نصوص واجهة عربية. ولنتيجة أكثر ثباتًا في عمل مستمر، أضف هذه الجملة إلى تعليمات مشروعك:

```
استخدم مهارة arabic-ux-writing كلما كتبت نص واجهة بالعربية أو عدّلته.
```

### الأوامر

اكتب `/` في مربع الرسالة، ثم اسم الأمر، واختره من القائمة.

- `review-arabic`: الصق النص العربي بعد الأمر، فيعرض Claude الملاحظات مع القاعدة التي خالفها كل عنصر والصياغة المقترحة، ثم النص كاملًا بعد التعديل.
- `write-arabic`: صف العنصر أو الشاشة التي تحتاجها، فيكتب Claude النص حسب قواعد الدليل، مع بدائل وسبب الاختيار.

في Cowork وClaude Code يمكنك أيضًا كتابة الاسم الكامل، مثل `/uxwritingar-style-guide:review-arabic`. وإذا أرسلت الأمر وحده، عرض عليك Claude مثالًا لتجربته.

صفحات الدليل كاملة موجودة داخل الإضافة، ولا تشغّل الإضافة أي برامج ولا ترسل أي بيانات.
