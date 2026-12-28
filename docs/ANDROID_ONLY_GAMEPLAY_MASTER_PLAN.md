# FRONTLINE — الخطة الشاملة لنسخة Android فقط

**الحالة:** خطة التنفيذ الرئيسية لمشروع Unreal الجديد  
**تاريخ المراجعة:** 27 كانون الأول 2026  
**المحرك:** Unreal Engine 5.9 / C++  
**المنصة المستهدفة:** Android ARM64 فقط — شاشة أفقية  
**نمط اللعب في النسخة الأولى:** لاعب واحد دون اتصال، حفظ محلي، وخصم آلي

---

## 1. القرار النهائي ونطاق المشروع

- اللعبة التي سنسلّمها هي **FRONTLINE على Android فقط**. لا توجد نسخة Windows أو PC ضمن هدف الإصدار.
- مشروع Unreal الجديد محفوظ تحت `Unreal/` وعلى الفرع `unreal-cloud-migration`.
- نسخة Godot الأصلية على `main` تبقى محفوظة كمرجع وظيفي؛ لا نحذفها ولا نستبدل ملفاتها.
- لا ننقل ملفات GDScript كما هي. ننقل **سلوك اللعبة وقواعدها وميزاتها وبيانات توازنها**، ثم نعيد كتابتها بلغة C++ وبنية Unreal.
- Generals / Zero Hour مرجع لفهم تقاليد ألعاب RTS فقط. لا ننسخ أسماءها أو فصائلها أو خرائطها أو نماذجها أو أيقوناتها أو نصوصها أو أصواتها. هوية FRONTLINE وعالم Relay Belt ومبانيها ووحداتها ورسوماتها أصلية.
- لا توجد مدفوعات حقيقية أو سوق مال حقيقي أو حساب إنترنت مطلوب للعب. Credits عملة خيالية داخل اللعبة فقط.

## 2. تدقيق نسخة Godot — ما الذي يجب ألا ننساه؟

تمت مراجعة `project.godot` و`README.md` و`GAME_DESIGN.md` و`docs/GENERALS_MECHANICS_RESEARCH.md` و`docs/RTS_CONTROLS_AND_GENERAL.md` و`docs/RTS_RESOURCE_LOGISTICS.md` و`docs/FRONTLINE_VISUAL_ECONOMY_SPEC.md` و`docs/FRONTLINE_SCREEN_FLOW.md` و`docs/PLAYTEST_GUIDE.md`، إضافة إلى أجزاء اللعب والاقتصاد والإنتاج والنتائج من `scripts/main.gd` وملفي المهمات والخرائط.

### أ. محتوى اللعبة الموجود في المصدر

| النظام | ما هو موجود في نسخة Godot |
|---|---|
| ساحات اللعب | خمس ساحات: Relay Plateau وFrostline وRedstone وGreenbelt وHarbor District |
| العمليات | خمس عمليات: Relay Belt وBlackout Protocol وSupply Line وFrontier Hold وFrontier Survey |
| الأهداف | ثلاث محطات Relay رئيسية، وحقول موارد محدودة، وقاعدة لكل طرف |
| أدوار الوحدات | Surveyor وEngineer وSentinel وBulwark وAegis وVanguard وSkyguard وWraith |
| المنشآت | Command Hub وWorkshop وGenerator وExtractor وRelay وBastion وResearch Lab وHangar وWarehouse وTrade Exchange |
| الموارد | Alloy وEnergy وCredits |
| الخدمات | إنتاج، طوابير، بناء تدريجي، صيانة، سعة تخزين، نقل موارد، سوق، ومبيعات تلقائية لفائض Alloy |
| القيادة | General بثلاث رتب، Command Points، ترقيات، وقدرات مرتبطة بملف القيادة |
| التقنية | أبحاث Armor وOptics وLogistics |
| المعلومات | Fog of War، خريطة مصغّرة، كشف مؤقت للمناطق، ومعلومات لا تظهر عن الخصم خارج مجال الرؤية |
| التحكم | تحديد فردي وجماعي، تشكيلات، Move، Attack-Move، Hold، Stop، Repair، Rally، وتحديد مجموعات |
| الذكاء الآلي | خصم يغيّر إنتاجه ويتنافس على محطات Relay ويتوسع اقتصادياً |
| التقدم | خبرة للوحدات، تقارير نتائج، سجل مهنة محلي، وحفظ محلي |
| التعلم | تدريب موجه يشرح الكاميرا والبناء وجمع الموارد والإنتاج والحركة والاستيلاء على الأهداف |
| الواجهة | قائمة بدء، ملف قائد محلي، اختيار عملية وساحة وصعوبة، واجهة ميدان سياقية، Pause، Manual، General، Operations، Market، وResults |
| اللغات | العربية RTL والإنجليزية LTR |

هذه قائمة ميزات يجب مطابقتها في مشروع Unreal قبل اعتبار التحويل مكتملاً. وجود ملف C++ يحمل اسم النظام لا يكفي؛ يجب أن تعمل الميزة داخل المباراة وتُختبر.

### ب. قواعد العمليات والنتائج الحالية

المصدر الحالي يحدد أكثر من طريقة للفوز:

1. تعطيل Command Hub الخاص بالخصم.
2. السيطرة على محطتين من ثلاث محطات Relay والاحتفاظ بهما للمدة المطلوبة في العملية.
3. بعض العمليات تستخدم السيطرة على المحطة المركزية وحدها بدلاً من شرط المحطتين.
4. عند انتهاء الوقت، تُقارن نتيجة الفريقين وفق ملكية الأهداف، وسلامة المنشآت، والوحدات المتبقية، والموارد. التعادل يُسجَّل كتعادل.

| العملية | نوع الهدف | مدة السيطرة | حد الوقت |
|---|---|---:|---:|
| Relay Belt | شبكي: محطتان من ثلاث | 65 ثانية | 15 دقيقة |
| Blackout Protocol | المحطة المركزية | 80 ثانية | 16 دقيقة |
| Supply Line | شبكي: محطتان من ثلاث | 55 ثانية | 12 دقيقة |
| Frontier Hold | شبكي: محطتان من ثلاث | 90 ثانية | 18 دقيقة |
| Frontier Survey | شبكي: محطتان من ثلاث | 180 ثانية | 45 دقيقة |

في Frontier Survey يوجد وقت افتتاحي قبل السماح بحسم هدف السيطرة. يجب أخذ هذه القواعد من `scripts/frontline_mission_director.gd`، لا من أرقام قديمة في وثائق سابقة.

### ج. الاقتصاد الحالي كما يطبقه المصدر

- البداية الافتراضية في Relay Belt هي 620 Alloy و360 Energy و1,000 Credits، مع اختلاف موارد البداية بحسب العملية.
- السوق يبدأ بمخزون 1,200 لكل من Alloy وEnergy؛ كمية الشراء والبيع من 50 إلى 500 وبخطوات 50.
- عند المخزون المرجعي 1,200، تعطي معادلة المصدر أسعاراً أولية لكل 100 وحدة: Alloy يشتريه اللاعب مقابل 125 Credits ويبيعه مقابل 82؛ Energy يشتريها مقابل 105 ويبيعها مقابل 70. يتغير السعر بحسب مخزون السوق ضمن نطاق محدد.
- السوق يرفض المعاملة عند نقص الرصيد أو المخزون أو سعة التخزين أو عند امتلاء محفظة Credits. المعاملة الناجحة تُحدّث الطرفين وتسجل في سجل محلي.
- Extractors تستخرج من حقول Alloy محدودة. Surveyors تنقل الحمولة بسعة 120 Alloy وبمعدل جمع أولي 18 Alloy في الثانية إلى Command Hub أو Warehouse مكتمل.
- Generators تنتج Energy. امتلاك Relay يضيف دخلاً اقتصادياً. كل Warehouse مكتمل يضيف 1,600 إلى سعة تخزين Alloy وEnergy.
- الوحدات والمنشآت المكتملة تستهلك upkeep من Energy. البناء غير المكتمل لا يُحسب كمنشأة تشغيلية مكتملة.
- Trade Exchange يبيع الفائض تلقائياً بمعدل أقصاه 1.25 Alloy في الثانية ويحافظ على احتياطي 160 Alloy، ويتوقف عند نفاد مخزون السوق أو امتلاء محفظة Credits.
- تدريب اللاعب يعطّل التداول الآلي والسوق.

**قاعدة نقل مهمة:** بعض وثائق المشروع القديمة تذكر أسعاراً مختلفة أو مدة سيطرة 32 ثانية، بينما المصدر الحالي أعلاه يستخدم قواعد أحدث. عند النقل نعتمد كود Godot الحالي ومصدر المهمة، ثم نوحد الوثائق حول القيم الفعلية. لا نخلط القيم القديمة بالجديدة.

### د. ما لم أجده في نسخة Godot

- لم أجد سقفاً إجمالياً موحداً لوحدات الجيش في المصدر الحالي.
- لم أجد سقفاً عاماً موحداً لعدد المنشآت على مستوى الفريق.
- لذلك سيكون **Army Supply Cap** و**Building Cap** نظامين جديدين في FRONTLINE Unreal، وليس ادعاءً بأنهما كانا موجودين في النسخة القديمة.

## 3. ما نتعلمه من Generals دون نسخها

دليل Generals يوضح فائدة تقسيم الشاشة إلى ساحة معركة، وشريط أوامر يتغير حسب التحديد، وخريطة رادارية تقفز إلى المكان، ومؤشر واضح للطاقة والمال، وطابور إنتاج يُظهر التقدم ويمكن إلغاء عنصره، ونافذة تقدم للقائد. هذه مبادئ RTS نافعة، لكننا سنعيد تصميمها للمس والهاتف بدلاً من نقل واجهة الكمبيوتر كما هي. (راجع دليل اللعبة، الصفحات المطبوعة 18–20).

**لمسة FRONTLINE الخاصة:** واجهة ميدانية تسمى داخلياً **Frontline Command Deck**، مع **Supply Flow** لمسارات نقل الموارد، و**Field Pulse** لإشعارات موجزة عن الدخل والإنشاء والهدف وحالة السعة. هذه لغة بصرية ووظيفية خاصة بالمشروع، وليست إعادة رسم لواجهة Generals.

## 4. تصميم Android أولاً

### الشاشة والاتجاه

- Landscape فقط.
- لا نعتمد على الماوس أو لوحة المفاتيح أو اختصارات الكمبيوتر في النسخة المسلّمة.
- كل أمر مهم له زر لمس واضح، وحجمه الابتدائي لا يقل عن 48dp تقريباً قبل معايرة الواجهة على الهاتف.
- الواجهة العربية RTL فعلياً، والإنجليزية LTR.
- تبقى ساحة اللعب أكبر مساحة مرئية، وتظهر القوائم كلوحات قابلة للطي أو التمرير.

### خريطة التحكم باللمس

| الإجراء | التحكم على Android |
|---|---|
| تحديد وحدة أو منشأة | لمسة واحدة على العنصر الصديق |
| تحديد وحدات من النوع نفسه | لمستان متتاليتان |
| تحريك وحدة أو مجموعة | تحديد ثم لمس الأرض |
| تحريك الكاميرا | سحب بإصبع واحد |
| تحديد مجموعة | ضغط مطوّل ثم سحب؛ يظهر إطار أزرق |
| تقريب وإبعاد | إصبعان: ضم أو إبعاد |
| تحريك الكاميرا بإصبعين | سحب بإصبعين |
| الانتقال لمكان | لمس الخريطة المصغرة |
| أوامر الوحدة | أزرار سياقية كبيرة في Command Deck |
| الإنتاج | لوحة منشأة قابلة للتمرير مع السعر والوقت والطابور |
| البناء | قائمة منشآت، شبح معاينة، زر تدوير، تثبيت أو إلغاء |
| Pause | زر ثابت وواضح بعيد عن حواف إيماءات النظام |

لا نضع زرّاً فوق منطقة لمس قد تُفسَّر على أنها تحريك للكاميرا. أولوية لمس الأزرار أعلى من أوامر أرض المعركة.

### تنظيم HUD

- **الشريط العلوي:** Credits وAlloy وEnergy، معدل الدخل، الاستهلاك، التخزين، وسعة الجيش.
- **ساحة اللعب:** القاعدة والطرق والموارد ومحطات Relay، مع عدم تغطية الهدف بلوحات دائمة.
- **الخريطة المصغرة:** نقاط الصديق والخصم المكتشفة، المحطات، الموارد، وإطار مجال الكاميرا.
- **Command Deck السفلي:** أوامر السياق حسب العنصر المحدد.
- **درج جانبي قابل للطي:** Operations، General، Economy Guide، Market، Manual.
- **بطاقة الهدف:** عداد السيطرة أو هدف العملية، مع وقت المباراة.
- **Supply Flow:** يوضح شحنات Surveyor والكمية المحمولة ووجهة الإيداع.
- **Army / Building Capacity:** يوضح المستخدم والمتاح مع سبب رفض الإنتاج أو البناء عند بلوغ الحد.

## 5. نظام الجيش والمباني الجديد

كل الأرقام التالية **قيم توازن أولية مقترحة** وليست قيماً من نسخة Godot. ستوضع في بيانات Balance قابلة للتعديل، وتُراجع باختبارات عدة عمليات وصعوبات.

### أ. سعة الجيش

- يبدأ Command Hub بسعة إمداد أساسية قدرها 12 نقطة.
- المنشآت المكتملة تضيف سعة إضافية وفق نوعها؛ الهدف المبدئي ألا يتجاوز السقف العام 40 نقطة قبل مراجعة الاختبارات.
- لكل دور وحدة كلفة سعة: الوحدات الخفيفة 1، وحدات الدعم/الميدان 2، الوحدات الثقيلة 3، ووحدات الجو المتخصصة 4 نقاط.
- تعرض الواجهة مثالاً واضحاً مثل: **Army Supply 18 / 40**، إضافة إلى العدد الفعلي للوحدات.
- الوحدة الموجودة في طابور الإنتاج تحجز سعتها قبل البدء، فلا يستطيع اللاعب إدخال طلبات تتجاوز السعة المتاحة.
- عند بلوغ الحد، يبقى زر الإنتاج ظاهراً لكن معطلاً، ويشرح مقدار السعة المطلوبة والمتاحة.
- إذا انخفضت السعة بسبب فقدان منشأة، لا تُحذف الوحدات القائمة تلقائياً؛ يتوقف الإنتاج الجديد إلى أن تصبح السعة كافية.
- يطبق النظام نفسه على الخصم الآلي، كي لا يمتلك جيشاً خارج القواعد.

### ب. سعة المنشآت

- حد إجمالي أولي: 24 منشأة إنشائية لكل فريق، ويشمل الإنشاء الجاري كي لا يمكن تجاوز السقف بإرسال عدة طلبات متتابعة.
- Command Hub واحد فقط؛ لا يسمح بإنشاء Command Hub ثانٍ.
- حدود أولية حسب النوع: Workshop حتى 3، Hangar حتى 2، Research Lab حتى 2، Trade Exchange حتى 2، Warehouse حتى 4.
- Extractor واحد لكل حقل موارد صالح؛ لا يمكن ربط أكثر من Extractor بالحقل نفسه.
- لا تدخل محطات Relay المحايدة الثلاث ضمن سقف المنشآت الإنشائية؛ فهي أهداف خريطة وليست مباني قاعدة عادية.
- عند بلوغ السقف، تشرح الواجهة أي حد تم بلوغه، ولا تخصم أي مورد.
- منشآت الخصم تخضع إلى القواعد نفسها.

### ج. المباني والإنتاج

تبقى أنواع Godot العشرة هي نقطة البداية. نراجع تكلفة كل منشأة ومدة بنائها وطاقتها ومتانتها ودخلها قبل اعتمادها في Unreal. كل منشأة يجب أن تملك:
- شكلًا مميزاً يسهل فهمه من الكاميرا البعيدة.
- تكلفة واضحة قبل وضعها.
- حالة معاينة صالحة/غير صالحة.
- نسبة بناء ووقت متبقٍ.
- حالة تشغيل وupkeep وسعة أو دخل إن كان لها أثر اقتصادي.
- زر معلومات وسبب واضح لأي تعطيل.

Workshop ينتج وحدات الأرض، وHangar ينتج وحدات الجو. لكل منشأة طابورها الخاص، ويمكن إلغاء عنصر مع إظهار قيمة الاسترداد بوضوح. لا نضيف أنواعاً جديدة قبل اكتمال الأنواع الموجودة واختبار توازنها.

## 6. شروط الفوز والخسارة — القاعدة الرسمية للنسخة الجديدة

| الحالة | النتيجة |
|---|---|
| تعطيل Command Hub المنافس | فوز مباشر |
| خسارة Command Hub الخاص باللاعب | خسارة مباشرة |
| السيطرة على محطتين Relay من ثلاث طوال مدة العملية | فوز |
| السيطرة على المحطة المركزية في عملية Blackout Protocol | فوز حسب مؤقت العملية |
| انتهاء الوقت | مقارنة نتيجة الطرفين |
| تعادل النتيجة عند انتهاء الوقت | تعادل مسجل في التقرير |

**احتساب نتيجة انتهاء الوقت:** ملكية Relay، سلامة البنية، عدد الوحدات الباقية وسلامتها، والموارد المتبقية. ستعرض شاشة النتيجة سبب الفوز أو الخسارة، مدة العملية، الوحدات والمنشآت الباقية، Relay المسيطر عليها، الموارد، خسائر كل طرف، وإحصائيات المهنة.

يجب أن يكون عداد السيطرة مرئياً، وأن يتوقف عند تعارض وجود الطرفين في منطقة الهدف، وأن يعود للصفر أو يتراجع حسب قاعدة العملية عند فقدان السيطرة. لا نضيف شرط إبادة كل الوحدات كشرط فوز افتراضي؛ نلتزم بأهداف FRONTLINE المميزة إلا إن أُضيف نمط جديد موثق لاحقاً.

## 7. اقتصاد اللعبة — عقد التنفيذ

1. **Alloy:** مادة البناء والإنتاج؛ مصدرها الحقول المحدودة وSurveyor.
2. **Energy:** مورد تشغيل؛ تنتجه Generators وتستهلكه الوحدات والمنشآت والخدمات.
3. **Credits:** رصيد تداول خيالي فقط؛ يأتي من البيع والخدمات التجارية المعلنة.
4. **Relays:** أهداف سيطرة ذات أثر اقتصادي، وليست مجرد نقاط شكلية.
5. **Warehouse:** يرفع سعة التخزين؛ لا يُحتسب قبل اكتمال البناء.
6. **Market:** يوضح كمية الصفقة والسعر ومخزون السوق والتأثير على الرصيد والتخزين قبل التأكيد.
7. **Trade Exchange:** يبيع الفائض آلياً مع الحفاظ على الحد الأدنى المحدد، ويوقف البيع إذا امتلأ المخزون أو الرصيد.
8. **Upkeep:** يظهر كقيمة مستقلة ومعدل صافٍ. إذا أصبحت Energy غير كافية، يظهر تحذير مفهوم وتُشرح المنشآت التي تأثرت.
9. **Supply Convoy:** يستهلك Command Point ويضيف الموارد إلى السعة المتاحة فقط.
10. **حفظ الاقتصاد:** كل قيمة ومخزون وصفقة وآخر معاملة تحفظ وتستعاد دون ازدواج في الخصم أو الإضافة.

لا توجد أي عملية شراء بأموال حقيقية، ولا تحويل Credits إلى مال حقيقي.

## 8. القائد والتقدم والتقنيات

- ثلاث رتب للقائد مع تكلفة الترقية الحالية في Godot: 280 Alloy + 160 Energy ثم 420 Alloy + 260 Energy.
- كل رتبة أعلى من الأولى تحسن سرعة الإنتاج 10% وفق القاعدة الحالية.
- سعة Command Points تبدأ من 3 وتزيد مع الترقية.
- الاستيلاء الأول على كل Relay يمنح نقطة مرة واحدة في المباراة.
- Supply Convoy يستهلك نقطة واحدة ويضيف 150 Alloy و100 Energy، مع احترام مساحة المخزن.
- تبقى ملفات القيادة الثلاثة ذات الطابع اللوجستي/الاستطلاعي/الهندسي، مع قدرات غير دائمة وتكلفة ووقت إعادة استخدام واضح.
- أبحاث Armor وOptics وLogistics تستمر، ويجب إظهار ما تفتحه كل تقنية قبل البحث.

## 9. الذكاء الآلي

- الخصم يتبع اقتصاداً مستقلاً وسقف وحدات ومبانٍ مماثلاً للاعب.
- يوسّع الاقتصاد عندما تسمح موارده وسعته.
- يختار الأهداف بناءً على ملكية Relay والضغط المرئي وحالة وحداته، لا على معلومات مخفية لا يستطيع اللاعب رؤيتها.
- يغير إنتاجه ضمن أدوار FRONTLINE الموجودة بدلاً من نسخ قوائم Generals.
- لكل صعوبة معاملات واضحة: موارد البداية، سرعة التوسع، أوقات الإنتاج والاستجابة. لا نرفع الصعوبة بالغش في قواعد المباراة.
- اختبارات AI تتكرر على بدايات ثابتة وتتحقق من عدم تعطل الطوابير أو تراكم الوحدات إلى ما فوق السعة.

## 10. اللمسة البصرية الخاصة بـ FRONTLINE

- هوية صناعية مستقبلية أصلية، ألوانها الدافئة الفاتحة والذهبي والزيتي والتركوازي، مع وضوح قوي على شاشة الهاتف.
- المباني أكبر وأكثر تميزاً في silhouette، ويستطيع اللاعب معرفة Command Hub وWorkshop وWarehouse وGenerator من بعيد.
- إعادة بناء مجسمات المركبات الحالية كأصول أصلية: تناسبات محسّنة، أسطح ومواد، تفاصيل خارجية زخرفية، إضاءة حالة، عجلات/مسارات مرئية ورسوم حركة نظيفة. لا ننسخ نماذج Generals أو صورها أو شعاراتها.
- تحسين الحركة البصرية للوحدات، دورانها، توقفها، حمل Surveyor للشحنة، ودخان/غبار خفيف غير مزعج.
- الإضاءة النهارية والظلال والتضاريس والطرق والخامات تتناسق بين الساحات الخمس.
- LODs، مواد مشتركة، instancing، تقليل الظلال والمؤثرات، وضبط جودة Low/Medium/High للهاتف.
- لا نزعم جودة AAA أو دقة نموذج قبل وجود أصل فعلي واختبار لقطة اللعب على الهاتف عند زوم قريب ومتوسط وبعيد.

## 11. مراحل التنفيذ حتى APK

| المرحلة | التسليم | بوابة القبول |
|---|---|---|
| 0. Android-only | حصر TargetPlatforms في Android، توثيق نطاق الهاتف، حفظ Godot كما هو | يفشل CI إذا ظهر Windows كهدف للعبة |
| 1. مطابقة الميزات | مصفوفة Godot → Unreal لكل نظام وبياناته وشاشاته وحفظه | لا يبقى نظام قديم بلا قرار: نقل أو تحسين أو استبعاد موثق |
| 2. أساس اللعب | خريطة Android، الكاميرا، اللمس، التحديد، الأوامر، minimap | اختبار اللمس والتحديد والأوامر على نسب شاشة مختلفة |
| 3. الاقتصاد | Alloy/Energy/Credits، السوق، الدخل، upkeep، المخازن والموارد المحدودة | اختبارات معاملة، حدود، حفظ واستعادة |
| 4. البناء | كل المنشآت، footprint، الشبكة، التشييد، التدوير، التفكيك والسعة | لا خصم عند وضع غير صالح ولا تجاوز للسعة |
| 5. الجيش والإنتاج | كل أدوار الوحدات، Workshop/Hangar، الطوابير، السعة، rally والعودة | لا تجاوز لحد الجيش حتى مع طوابير متعددة |
| 6. الأهداف والنتائج | Relay، Command Hub، مدد المهمات، score timeout، win/loss/draw | اختبارات لكل سبب نتيجة ولكل عملية |
| 7. القائد والبحث | General، CP، Convoy، doctrine upgrades، veterancy، career | حفظ التقدم وعدم منح مكافأة Relay مرتين |
| 8. الخصم الآلي | اقتصاد مستقل، توسع وأهداف، حدود وحدات ومنشآت | تكرار سيناريوهات ثابتة دون توقف أو موارد سالبة |
| 9. الواجهة والرسوم | كل صفحات اللعبة بالعربية والإنجليزية، المباني والمركبات الأصلية، الصوت والحركة | لا أزرار شكلية، لا نصوص مقطوعة، ولا تداخل لمس |
| 10. Android optimization | اختبار الذاكرة والحرارة والإطارات والتحميل والحجم | استقرار جلسة طويلة على جهاز فعلي |
| 11. إصدار APK | طبخ Unreal، توقيع Debug للتجربة، فحص APK وتثبيته واختباره | APK يثبت ويفتح ويبدأ عملية كاملة ويحفظ/يحمّل |

لا ننتقل من مرحلة إلى التالية بمجرد إنشاء الملفات؛ يلزم فحص مصدر، ثم ترجمة Unreal، ثم تشغيل فعلي عندما تتوفر بيئة المحرك الكاملة.


### ما أصبح مطبقاً في فرع Unreal

- TargetPlatforms = Android فقط.
- واجهات لمس متجاوبة وقوائم البناء/السوق/الإنتاج والقائد قابلة للتمرير.
- سوق بكمية 50–500 وسعر حساس لمخزون السوق.
- تكاليف المباني والوحدات وأزمنة الإنشاء والإنتاج والاقتصاد والصيانة الأساسية موائمة لقواعد Godot الحالية.
- سعة جيش أولية 40 نقطة وسقف منشآت 24، مع حدود خاصة لبعض الأنواع. هذه حدود جديدة في FRONTLINE وليست من Godot.
- شروط العمليات الخمس وعداد الوقت والنتيجة والتعادل والحفظ بالإصدار2 موجودة في مصدر Unreal.
- تبقى شاشة اختيار العملية والساحة والصعوبة، اقتصاد الخصم الحي، كامل محتوى الخرائط، الاختبار داخل محرك Unreal، ثم إنتاج APK غير مكتملة.

## 12. بوابات بناء Android

- المشروع مضبوط على Android فقط.
- بنية التسليم المستهدفة ARM64.
- يجب استخدام SDK/NDK/JDK المتوافقة مع إصدار Unreal 5.9 الفعلي. تشير ملاحظات UE 5.9 الرسمية إلى NDK r27c وJDK 21 وBuild Tools 36 وCMake 3.22.1، مع مراجعة target/min SDK وقت التجميع.
- فحص GitHub الحالي يثبت وجود بعض أدوات Android فقط؛ لا يثبت أن Unreal Engine كامل موجود أو أن APK بُني.
- نحتاج Engine build environment مرخصاً ومكتمل الأدوات؛ GitHub runner الحالي ليس بحد ذاته دليلاً على القدرة على ترجمة لعبة Unreal.
- لا تُدمج تغييرات Unreal في `main` ولا يُغلق PR #18 على أنه جاهز حتى تنجح ترجمة C++، تشغيل المباراة، الحفظ/التحميل، وتصدير APK.
- APK الأول سيكون للتجربة المباشرة على الهاتف، وليس إعلاناً عن جاهزية متجر Google Play.

## 13. اختبارات القبول على الهاتف

1. بداية جديدة، اختيار العملية والساحة، ثم دخول المباراة.
2. تعليمات التدريب الأساسية دون ازدحام الواجهة.
3. تحديد فرد ومجموعة، تحريك الكاميرا، التكبير، والخريطة المصغرة.
4. وضع كل نوع مبنى، إلغاء المعاينة، وتأكيد المكان الصحيح.
5. بناء اقتصاد موجب وسالب للطاقة، ومشاهدة upkeep والتحذير.
6. نقل Surveyor إلى حقل، تحميله، تسليمه، وامتلاء المخزن دون فقد الشحنة.
7. إنتاج وحدات مع بلوغ سقف الجيش، وتحرير السعة بعد انتهاء وحدة/إزالتها.
8. بلوغ حد المباني، والتأكد من رفض البناء دون خصم.
9. شراء/بيع السوق وامتلاء المخزون/المخزن والمحفظة.
10. حفظ وإغلاق وفتح واستعادة الحالة.
11. إتمام كل طريقة فوز وخسارة وتعادل، والتأكد من تقرير النتيجة.
12. العربية RTL والإنجليزية LTR، أحجام النصوص، مناطق الإيماءات، وعدم حجب الأزرار.
13. جلسة مطولة لقياس الإطارات والذاكرة والحرارة والتحميل؛ الهدف الأولي 30 FPS مستدامة، ويُذكر القياس الفعلي لا التوقع.

## 14. ما لن نعتبره إنجازاً

- وجود header أو class بلا ارتباط بواجهة اللعب.
- نجاح فحص نصوص Python على الملفات وحده.
- نجاح فحص SDK دون ترجمة Unreal.
- APK غير مثبت أو لا يصل إلى مباراة قابلة للعب.
- واجهة تعرض أزراراً لا تنفذ أوامر.
- ادعاء أن رسوم المركبات نهائية قبل مشاهدة نموذجها في كاميرا اللعب.
- نقل أسماء ورسوم وأصوات وخرائط لعبة أخرى بدلاً من هوية FRONTLINE.

## 15. المصادر والمراجع

### مصادر FRONTLINE
- `GAME_DESIGN.md`
- `docs/GENERALS_MECHANICS_RESEARCH.md`
- `docs/RTS_CONTROLS_AND_GENERAL.md`
- `docs/RTS_RESOURCE_LOGISTICS.md`
- `docs/FRONTLINE_VISUAL_ECONOMY_SPEC.md`
- `docs/FRONTLINE_SCREEN_FLOW.md`
- `docs/PLAYTEST_GUIDE.md`
- `scripts/main.gd`
- `scripts/frontline_mission_director.gd`
- `scripts/frontline_map_catalog.gd`

### مرجع Generals
- دليل Generals، قسم Battle Window وPower/Money Meters وRadar Map وProduction Queue وGenerals Window: https://gamepedia.cursecdn.com/cnc_gamepedia_en/b/b8/Command_and_Conquer_-_Generals_-_UK_Manual_-_PC.pdf

### وثائق Android الرسمية لـ Unreal Engine 5.9
- Android Development Requirements: https://dev.epicgames.com/documentation/unreal-engine/android-development-requirements-for-unreal-engine?application_version=5.9
- Android Support: https://dev.epicgames.com/documentation/unreal-engine/android-support-for-unreal-engine?application_version=5.9
- Packaging Android Projects: https://dev.epicgames.com/documentation/unreal-engine/packaging-android-projects-in-unreal-engine?application_version=5.9
- UE 5.9 Release Notes: https://dev.epicgames.com/documentation/unreal-engine/unreal-engine-5-9-release-notes

---

**الحالة الحالية:** إعداد Unreal مضبوط الآن على Android فقط. أنظمة اللعب الموجودة في الفرع هي أساس إعادة البناء، وليست بعد لعبة مكتملة. لم يتم بعد تأكيد ترجمة مشروع Unreal الكامل أو إنشاء APK قابل للتثبيت. هذه الخطة هي مرجع التنفيذ والقبول إلى أن يصبح APK جاهزاً.





### Rival Research Lab economic progression added

The rival now earns Research Points from an operational Research Lab and buys four economic/logistics tracks from its own Credits/Alloy/Energy: Alloy Refinement, Power Management, Logistics Coordination and Industrial Automation. Their modifiers affect Alloy income, Energy demand, Surveyor capacity and expansion cooldown. Research points/levels are persisted in local save schema v10.

### Pre-match deployment flow added

The deployment screen now includes five image-first operation choices, three opponent-economy difficulty tiers, and two development theatres: Frontier Test Range (open layout) and Cinder Basin (rotated/offset bases, moved resource/Relay points and three ridge barriers). The selected operation, difficulty and theatre are applied before the blockout battlefield is spawned. Difficulty affects mission timer/hold requirements, rival economy income, expansion cadence and logistics ceiling. Operation, difficulty and theatre are persisted in Save v10. Both theatres still use temporary flat-floor/blockout terrain and need final map art/camera QA.

### Rival economy foundation added

The rival now has an independent Credits/Alloy/Energy wallet, fractional income accounting, team-aware Surveyor gathering and an economic expansion planner that checks grid space and facility limits before constructing Generator, Extractor, Warehouse, Workshop and later support facilities. This ledger is included in save schema v10. The current rival planner is not yet a full unit-producer or technology strategist; those are still Phase A tasks.


### Two theatre layouts and rival research — Save v10

The deployment screen now offers **Frontier Test Range** and **Cinder Basin**. Cinder Basin uses a transformed north/south deployment, relocated player/rival Alloy deposits, relocated starting bases/units/Relays and three raised ridge blockout barriers around the central pass. The selected theatre is saved and restored under Save v10. This is a second playable layout/blockout, not a fully authored second terrain: both layouts still share the temporary flat test floor.

The rival's Research Lab now produces Rival Research Points and automatically purchases four economic/logistics tracks with only its own ledger: Alloy Refinement (+12% extractor income per level, two levels), Power Management (-8% energy demand per level, two levels), Logistics Coordination (+1 Surveyor cap), and Industrial Automation (-10% expansion cooldown per level, two levels). Research points and levels persist in Save v10. It still lacks a full rival army supply, broad unit production and advanced strategic adaptation.


### Player Research Lab — Save v10

The player can invest in four research tracks from the scrollable General panel. Every completed friendly Research Lab generates 0.8 Research Points per second (500-point storage cap). Unlocks spend Research Points and the player's Credits/Alloy/Energy:
- Alloy Refinement: +12% Extractor yield per level (2).
- Power Management: -8% Energy upkeep per level (2).
- Logistics Coordination: +10% friendly Surveyor efficiency and +2 Army Supply per level (2).
- Industrial Automation: -10% building construction time and +5% unit-production speed per level (2).
Research points and levels persist in Save v10. This is separate from General skill points and rival economic research.

## Current parallel delivery status — Phase A + B

**Phase A:** Power/output affects production speed; General industrial planning is applied; build and production catalogues use image-first cards; building/unit mesh paths and ground pivots are integrated into C++ with fallbacks. A five-operation / three-difficulty / two-theatre Android deployment screen is implemented and applies the selected map layout before starting the world. Rival economic Research Lab upgrades are now implemented and saved in v9. Remaining items include full rival supply/production/technology strategy, production-grade terrain and additional theatres, complete neutral interactions and environmental systems.

**Phase B:** The cloud Blender kit now contains **22 original assets**: 10 buildings, 8 vehicles/unit roles and 4 environment assets (AlloyDeposit, CinderRidge, FrontierTerrain, CinderTerrain). Each ships as GLB, editable `.blend` source and PNG preview with packed 256×256 Base Color, Roughness and tangent-space Normal maps. The 300m × 300m Frontier and Cinder terrain tiles use 33×33 low-relief grids and continuous UVs; GameMode selects the matching tile and uses a separate box collision slab, with an engine Plane fallback. The validated artifact contains 67 files (22 GLB + 22 BLEND + 22 PNG + manifest), about 67.4 MB. The latest 22-image contact sheet was visually inspected. The UE Interchange import script is ready for the meshes and textures, but has not yet been executed in a full UE 5.9 Editor environment. These are first-pass stylized assets; LODs, more advanced collisions, animation, final environment dressing and mobile performance QA remain.

## 3. New implementation blueprint and phase order

The detailed feature inventory, FRONTLINE equivalents, visual requirements and acceptance gates are in [GENERALS_INSPIRED_FEATURE_BLUEPRINT.md](GENERALS_INSPIRED_FEATURE_BLUEPRINT.md).

Execution order requested for the project:
1. Complete the Generals-inspired RTS feature set and touch-first image-based Android interface.
2. Build original models, buildings, vehicles, animation, lighting, audio and realism, using Blender in the cloud content pipeline.
3. Compile the complete Unreal project and produce/test the Android APK on a real device.
4. Add FRONTLINE-only world and gameplay features after the first stable APK.
5. Build the public APK download website last.

The feature blueprint is the scope definition; a passing source check does not mark its phase complete.



Cinder Basin visual integration: the C++ GameMode now loads the original `SM_CinderRidge` environment asset for its three ridge segments and attaches a separate box collision component. The engine cube remains a fallback when the GLB has not been imported.
