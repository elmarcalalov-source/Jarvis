# Modellər və agentlər — sadə izah

Jarvis **Claude Code** üzərində işləyir. Claude Code-un içində bir neçə fərqli "beyin" (model) var və Jarvis işə görə onlardan istifadə edə bilir. Bu səhifə onları sadə dillə izah edir.

## Modellər: hansı nə üçündür?

| Model | Qısaca | Nə vaxt | Sürət | Limit xərci |
|---|---|---|---|---|
| **Fable** | Ən güclüsü — Jarvis-in tövsiyə olunan əsas "beyni" | Sizi öyrənmək, böyük və mürəkkəb layihələr, dərin analiz, çətin qərarlar | Ən yavaş | Ən çox |
| **Opus** | Güclü işçi | Ciddi gündəlik ağır işlər: böyük sənəd, çoxaddımlı tapşırıq, kod | Orta | Çox |
| **Sonnet** | Sürətli və balanslı | Adi gündəlik işlər: yazı, xülasə, cədvəl, kiçik düzəlişlər | Sürətli | Orta |
| **Haiku** | Ən cəld | Kiçik, sadə işlər: tez sual, qısa tərcümə, fayl adlandırma | Ən sürətli | Ən az |

Sadə qayda: **model nə qədər güclüdürsə, o qədər yaxşı düşünür, amma o qədər yavaşdır və abunəliyinizin limitini o qədər tez xərcləyir.** Kiçik işlər üçün ən güclü model şərt deyil — çörək almağa yük maşını ilə getmirlər.

**Tövsiyəmiz:** Jarvis-in əsas "beyni" **Fable** olsun. Səbəb sadədir: ən dərin düşünən odur, sizi və işinizi ən yaxşı o öyrənir, böyük layihələri ən etibarlı o aparır. Sürətli, kiçik köməkçi işlər üçün isə **Sonnet** və **Haiku** — onları çox vaxt köməkçi agentlər işlədir.

> Hansı modellərin sizdə mövcud olduğu Claude abunəliyinizdən asılıdır. Siyahını Claude Code-da `/model` yazaraq görə və dəyişə bilərsiniz.

### Praktik nümunələr

- "Bu e-poçta nəzakətli cavab yaz" → **Haiku** və ya **Sonnet** bəs edir.
- "Bu 40 səhifəlik müqaviləni oxu, riskləri çıxar" → **Opus**.
- "Şirkətin bütün hesabat sistemini yenidən qur, plan hazırla və icra et" → **Fable**.
- "Excel faylındakı sütunları birləşdir" → **Sonnet**.
- "Bu layihənin bütün kodunu analiz et, zəif yerləri tap" → **Opus** və ya **Fable**, üstəlik köməkçi agentlər.

## Agentlər (subagent) nədir?

Təsəvvür edin ki, Jarvis bir **komanda rəhbəridir**. Böyük iş gələndə onu hissələrə bölür və hər hissəni ayrı bir **köməkçi agentə** verir. Agentlər:

- **paralel işləyir** — üç agent üç qovluğu eyni vaxtda araşdırır, iş üç dəfə tez bitir;
- **arxa planda işləyir** — siz Jarvis ilə danışmağa davam edirsiniz, agent isə öz işini görür;
- **ayrı "masada" işləyir** — hər agent yalnız öz hissəsinə baxır, əsas söhbəti qarışdırmır;
- sonda nəticəni rəhbərə (Jarvis-ə) qaytarır, o da sizə yığcam cavab verir.

Nümunə: "Kompüterimdəki bütün layihələri analiz et" desəniz, Jarvis hər layihəyə bir agent göndərə bilər, sonra nəticələri bir hesabatda birləşdirər.

Agentlər pulsuz deyil: hər agent ayrıca işləyir və limit xərcləyir. Ona görə Jarvis onları yalnız həqiqətən fayda verəndə işlədir.

## Jarvis hansını nə vaxt seçəcək?

Tanışlıq zamanı sizdən bir sual soruşulur: **hansı iş üslubu sizə uyğundur?**

| Üslub | Nə deməkdir |
|---|---|
| **Maksimum keyfiyyət** (tövsiyə) | Əsas beyin Fable; sürətli köməkçi işlər Sonnet/Haiku ilə. Ən yaxşı nəticə, amma daha yavaş və limit daha tez bitir. |
| **Balanslı** | Adi işlər Sonnet ilə, mürəkkəb işlər Opus/Fable ilə; böyük işlərdə agentlər. |
| **Sürətli və qənaətli** | Adi işlər yüngül modellə görülür; güclü model və agentlər yalnız zəruri olanda. Limit uzun çəkir. |

Seçiminiz yaddaşa yazılır və Jarvis ona əməl edir. Razı olsanız, seçdiyiniz model Claude Code-un standart modeli edilir (hər açılışda özü seçilir). Sessiya daxilində modeli siz `/model` əmri ilə dəyişirsiniz; Jarvis isə lazım olanda tövsiyə verir: *"Bu iş böyükdür — daha güclü modelə keçməyi tövsiyə edirəm."*

Fikrinizi istənilən vaxt dəyişə bilərsiniz — sadəcə deyin: **"bundan sonra qənaətli işlə"** və ya **"bu iş üçün maksimum keyfiyyət istəyirəm"**.

## Tez-tez verilən suallar

**Limitim tez bitir, nə edim?** "Qənaətli işlə" deyin və adi işlər üçün `/model` ilə Sonnet və ya Haiku seçin.

**Cavablar səthi gəlir.** `/model` ilə daha güclü modelə keçin və ya deyin: "bunu dərindən analiz et".

**Agentlər kompüterimdə nəsə dəyişə bilər?** Agentlər Jarvis ilə eyni icazələrlə işləyir. İcazə rejimi haqqında: [README — Məxfilik və təhlükəsizlik](../../README.md#məxfilik-və-təhlükəsizlik).
