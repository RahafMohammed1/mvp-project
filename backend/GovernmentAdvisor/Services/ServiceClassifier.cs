using System;

namespace GovernmentAdvisor.Services
{
    public static class ServiceClassifier
    {
        public static string GetService(string question)
        {
            if (string.IsNullOrWhiteSpace(question)) 
                return "unknown";

            var q = question.ToLower();

            // ---------- استعلام حالة الوثائق ----------
            if (MatchesAny(q, "جواز", "جوازي") && MatchesAny(q, "تحقق", "حالة", "هل", "ما")) 
                return "info_passport";

            if (MatchesAny(q, "هوية", "بطاقة", "هويتي") && MatchesAny(q, "تحقق", "حالة", "هل", "ما")) 
                return "info_national_id";

            if (MatchesAny(q, "رخصة", "قيادة", "رخصتي") && MatchesAny(q, "تحقق", "حالة", "هل", "ما")) 
                return "info_driving_license";

            // ---------- استعلام جميع الوثائق المنتهية ----------
            if (MatchesAny(q, "الوثائق المنتهية", "المنتهية", "وثائقي") ||
                q.Contains("الحالة الحالية للوثائق") ||
                q.Contains("استعلام عن جميع الوثائق"))
                return "info_expired";

            // ---------- خدمات التجديد والإصدار ----------
            if ((MatchesAny(q, "جواز", "جوازي") || MatchesAny(q,"تجديد الجواز")) && MatchesAny(q,"تجديد","اجدد")) 
                return "renew_passport";

            if (MatchesAny(q,"نقل","انقل") && MatchesAny(q,"ملكية")) 
                return "transfer_vehicle";

            if (MatchesAny(q, "تأشيرة", "عاملة", "تاشيرة")) 
                return "issue_visa";

            if (MatchesAny(q, "رخصة", "رخصتي") && MatchesAny(q, "تجديد", "اجدد")) 
                return "renew_license";

            if (MatchesAny(q, "هويتي", "هوية", "بطاقة الهوية") && MatchesAny(q, "تجديد", "اجدد")) 
                return "renew_national_id";

            if (MatchesAny(q, "رخصة قيادة", "قيادة") && MatchesAny(q, "تجديد", "اجدد")) 
                return "issue_driving_license";

            // ---------- غير معروف ----------
            return "unknown";
        }

        // دالة مساعدة: تتحقق إذا كانت أي كلمة موجودة في النص
        private static bool MatchesAny(string text, params string[] keywords)
        {
            foreach (var word in keywords)
            {
                if (text.Contains(word))
                    return true;
            }
            return false;
        }
    }
}
