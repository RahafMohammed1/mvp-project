using System;
using System.Diagnostics;

namespace GovernmentAdvisor.Services
{
    public static class PrologEngine
    {
        public static string RunService(string serviceName)
        {
            return RunPrologCommand($"run({serviceName})");
        }

        public static string RunServiceInfo(string document)
        {
             string command;
             // حالة جميع الوثائق المنتهية
             if (document == "expired")
              {
                 command = "run_info_expired";
              }
              // حالة وثيقة واحدة
            else if (document == "passport" ||
                     document == "national_id" ||
                     document == "driving_license")
             {
                 command = $"run_info({document})";
             }
             else
             {
                return "{\"error\":\"Unknown document type\"}";
             }
             return RunPrologCommand(command);
        }


        private static string RunPrologCommand(string command)
        {
            try
            {
                var psi = new ProcessStartInfo
                {
                    FileName = "swipl",
                    Arguments = $"-s ../../rules/eligibility.pl -g {command},halt.",
                    RedirectStandardOutput = true,
                    RedirectStandardError = true,
                    UseShellExecute = false,
                    CreateNoWindow = true
                };

                using var process = Process.Start(psi);
                string output = process.StandardOutput.ReadToEnd();
                string err = process.StandardError.ReadToEnd();
                process.WaitForExit();

                if (!string.IsNullOrWhiteSpace(err))
                {
                    return $"{{\"error\":\"Prolog error: {EscapeJson(err)}\"}}";
                }
                if (string.IsNullOrWhiteSpace(output))
                {
                    return "{\"error\":\"No output from Prolog\"}";
                }

                return output.Trim();
            }
            catch (Exception ex)
            {
                return $"{{\"error\":\"Exception running Prolog: {EscapeJson(ex.Message)}\"}}";
            }
        }

        private static string EscapeJson(string s)
        {
            if (string.IsNullOrEmpty(s)) return "";
            return s.Replace("\\", "\\\\").Replace("\"", "\\\"").Replace("\r","").Replace("\n","\\n");
        }
    }
}
