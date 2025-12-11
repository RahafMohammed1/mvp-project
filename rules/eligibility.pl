:- use_module(library(json)).

% ----------------------------------------------------
%               حقائق تجريبية (Mock Facts)
% ----------------------------------------------------

national_id_valid(false).
passport_expired(true).
insurance_valid(false).
inspection_valid(true).
income(12000).
active_visas(0).
has_unpaid_fines(false).
license_valid(true).
age(25).   % مثال على عمر المواطن

% ----------------------------------------------------
%          ربط الأسئلة بكلمات الخدمة (Mapping)
% ----------------------------------------------------

map_question_to_service("تجديد الجواز", renew_passport).
map_question_to_service("أريد تجديد الجواز", renew_passport).
map_question_to_service("ابي اجدد الجواز", renew_passport).

map_question_to_service("نقل ملكية", transfer_vehicle).
map_question_to_service("أبغى أنقل الملكية", transfer_vehicle).

map_question_to_service("اصدار تاشيرةعاملة منزلية", issue_visa).
map_question_to_service("تأشيرة", issue_visa).

map_question_to_service("تجديد الرخصة", renew_license).
map_question_to_service("تجديد الهوية", renew_national_id).

map_question_to_service("رخصة قيادة", issue_driving_license).

map_question_to_service(_, unknown).   % أي سؤال آخر → غير معروف

% ----------------------------------------------------
%               قواعد الخدمات ( Rules)
% ----------------------------------------------------

% ---------- تجديد الجواز ----------
service(renew_passport, Result, Reason, Steps, Links, Images) :-
    national_id_valid(true),
    passport_expired(true),

    Result = "✔ يمكنك تجديد الجواز.",
    Reason = "الهوية صالحة والجواز منتهي، يمكنك التجديد.",

    Steps = [
        "1) تسجيل الدخول على منصة أبشر أفراد.",
        "2) الذهاب إلى: خدماتي → الجوازات → تجديد جواز.",
        "3) رفع المستندات المطلوبة (الهوية/صورة).",
        "4) سداد الرسوم إلكترونياً عبر سداد أو الدفع الإلكتروني.",
        "5) تحديد موعد استلام أو استقبال الجواز من الفرع."
    ],

    Links = ["https://www.absher.sa"],
    
    Images = [
        "http://localhost:5000/images/passport_step1.png",
        "http://localhost:5000/images/passport_step2.png"
    ],!.

service(renew_passport, "❌ لا يمكنك تجديد الجواز.", Reason, [], [], []) :-
    ( national_id_valid(false) -> Reason = "الهويه غير صالحة"
    ; passport_expired(false) -> Reason = "الجواز لم ينتهي بعد"
    ).

% ---------- تجديد الرخصة ----------
service(renew_license, Result, Reason, Steps, Links, Images) :-
    license_valid(false),

    Result = "✔ يمكنك تجديد الرخصة.",
    Reason = "الرخصة منتهية، ويمكنك التجديد الآن.",

    Steps = [
        "1) الدخول على أبشر أفراد.",
        "2) خدماتي → المرور → تجديد الرخصة.",
        "3) رفع المستندات المطلوبة.",
        "4) سداد الرسوم إلكترونياً."
    ],

    Links = ["https://www.absher.sa"],
    Images = ["http://localhost:5000/images/license_step1.png"],
    !.

service(renew_license, "❌ لا يمكنك تجديد الرخصة.", Reason, [], [], []) :-
    license_valid(true),
    Reason = "الرخصة صالحة حالياً، لا تحتاج للتجديد".

% ---------- نقل ملكية المركبة ----------
service(transfer_vehicle, Result, Reason, Steps, Links, Images) :-
    inspection_valid(true),
    insurance_valid(true),
    has_unpaid_fines(false),

    Result = "✔ يمكنك نقل ملكية المركبة.",
    Reason = "جميع الشروط (الفحص، التأمين، المخالفات) مستوفاة.",

    Steps = [
        "1) الدخول على أبشر مركبات.",
        "2) خدمات المركبات → مبايعة المركبات.",
        "3) رفع وثيقة الفحص والتأمين وسداد أي رسوم.",
        "4) توثيق الصفقة إلكترونياً."
    ],

    Links = ["https://www.absher.sa"],
    Images = ["http://localhost:5000/images/transfer_1.png"],
    !.

service(transfer_vehicle, "❌ لا يمكنك نقل الملكية.", Reason, [], [], []) :-
    ( inspection_valid(false)  -> Reason = "الفحص الفني غير صالح"
    ; insurance_valid(false)   -> Reason = "التأمين غير صالح"
    ; has_unpaid_fines(true)   -> Reason = "يوجد مخالفات غير مسددة"
    ; Reason = "تحقق من الشروط"
    ).

% ---------- إصدار تأشيرة عاملة منزلية ----------
service(issue_visa, Result, Reason, Steps, Links, Images) :-
    income(I), I > 7500,
    active_visas(0),

    Result = "✔ يمكنك إصدار تأشيرة عاملة منزلية.",
    Reason = "الدخل كافي ولا توجد تأشيرات نشطة.",

    Steps = [
        "1) افتح أبشر أفراد.",
        "2) خدماتي → الجوازات → الاستقدام.",
        "3) تعبئة بيانات العامل وتحميل المستندات.",
        "4) سداد الرسوم عبر السداد/المدفوعات.",
        "5) متابعة حالة الطلب من لوحة الطلبات."
    ],

    Links = ["https://www.absher.sa"],
    Images = ["http://localhost:5000/images/passport_step1.png", 
              "http://localhost:5000/images/visa_step2.png"],
    !.

service(issue_visa, "❌ لا يمكنك إصدار تأشيرة حالياً.", Reason, [], [], []) :-
    ( income(I), I =< 7500 -> Reason = "الدخل غير كافٍ"
    ; active_visas(AV), AV > 0 -> Reason = "لديك تأشيرات نشطة"
    ; Reason = "تحقق من الشروط"
    ).

% ---------- تجديد الهوية ----------
service(renew_national_id, Result, Reason, Steps, Links, Images) :-
    national_id_valid(false),

    Result = "✔ يمكنك تجديد الهوية.",
    Reason = "بطاقة الهوية منتهية، تحتاج للتجديد.",

    Steps = [
        "1) الدخول على أبشر أفراد.",
        "2) خدماتي → الأحوال المدنية → تجديد بطاقة الهوية.",
        "3) رفع المستندات المطلوبة.",
        "4) سداد الرسوم."
    ],

    Links = ["https://www.absher.sa"],
    Images = ["http://localhost:5000/images/passport_step2.png" , 
               "http://localhost:5000/images/id_step2.png"],
    !.

service(renew_national_id, "❌ لا يمكنك تجديد الهوية.", Reason, [], [], []) :-
    national_id_valid(true),
    Reason = "بطاقة الهوية صالحة حالياً، لا تحتاج للتجديد".

% ---------- إصدار رخصة قيادة ----------
service(issue_driving_license, Result, Reason, Steps, Links, Images) :-
    age(A), A >= 18,

    Result = "✔ يمكنك إصدار رخصة قيادة.",
    Reason = "العمر مناسب ولديك الشروط المطلوبة.",

    Steps = [
        "1) الدخول على أبشر أفراد.",
        "2) خدماتي → المرور → إصدار رخصة قيادة.",
        "3) رفع المستندات المطلوبة.",
        "4) سداد الرسوم."
    ],

    Links = ["https://www.absher.sa"],
    Images = ["http://localhost:5000/images/passport_step2.png",
              "http://localhost:5000/images/driving_license_step1.png"],
    !.

service(issue_driving_license, "❌ لا يمكنك إصدار رخصة قيادة.", Reason, [], [], []) :-
    age(A), A < 18,
    Reason = "العمر أقل من 18، لا يمكنك إصدار رخصة القيادة".

% ---------- خدمة غير معروفة ----------
service(unknown, "الخدمة غير معروفة.", "لا يمكن تحديد الخدمة من السؤال.", [], [], []).

% ----------------------------------------------------
%       واجهة تشغيل موحدة لإخراج JSON
% ----------------------------------------------------

run(ServiceAtom) :-
    ( service(ServiceAtom, Result, Reason, Steps, Links, Images) -> true
    ; service(unknown, Result, Reason, Steps, Links, Images)
    ),

    JSON = json{
        result: Result,
        reason: Reason,
        steps: Steps,
        links: Links,
        images: Images
    },

    json_write(current_output, JSON).

% ----------------------------------------------------
%          استعلام حالة وثيقة واحدة
% ----------------------------------------------------

run_info(Doc) :-
    ( Doc = passport ; Doc = national_id ; Doc = driving_license ),
    info(Doc, Status, Reason),
    JSON = json{ document: Doc, status: Status, reason: Reason },
    json_write(current_output, JSON).

info(passport, Status, Reason) :-
    ( passport_expired(true) ->
        Status = "منتهي",
        Reason = "الجواز منتهي، يجب تجديده"
    ;   Status = "ساري",
        Reason = "الجواز صالح حالياً"
    ).

info(national_id, Status, Reason) :-
    ( national_id_valid(true) ->
        Status = "ساري",
        Reason = "الهوية صالحة"
    ;   Status = "منتهي",
        Reason = "بطاقة الهوية منتهية"
    ).

info(driving_license, Status, Reason) :-
    ( license_valid(true) ->
        Status = "ساري",
        Reason = "رخصة القيادة صالحة"
    ;   Status = "منتهي",
        Reason = "رخصة القيادة منتهية، يجب تجديدها"
    ).

    

% ----------------------------------------------------
%     استعلام جميع الوثائق المنتهية (مهم جداً)
% ----------------------------------------------------

run_info_expired :-
    Documents = [passport, national_id, driving_license],

    findall(
        json{
            document: DocName,
            status: Status,
            reason: Reason
        },
        (
            member(Doc, Documents),
            info(Doc, Status, Reason),
            Status = "منتهي",
            (
                Doc = passport        -> DocName = "الجواز"
            ;   Doc = national_id     -> DocName = "الهوية"
            ;   Doc = driving_license -> DocName = "رخصة القيادة"
            )
        ),
        ExpiredDocs
    ),

    json_write(current_output, ExpiredDocs).


    
