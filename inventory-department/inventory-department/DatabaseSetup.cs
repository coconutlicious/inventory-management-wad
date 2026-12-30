using System;
using System.Data.SqlClient;
using System.IO;
using System.Text.RegularExpressions;

namespace inventory_department
{
    // Creates the database the first time the website runs. After that it does nothing.
    public static class DatabaseSetup
    {
        public static void Run(string scriptPath)
        {
            SqlConnectionStringBuilder settings = new SqlConnectionStringBuilder(Db.ConnectionString);

            // On our own computers we create the database. A hosting company gives us an empty one instead.
            if (settings.DataSource.StartsWith("(LocalDB)", StringComparison.OrdinalIgnoreCase))
                CreateDatabase(settings);

            using (SqlConnection con = new SqlConnection(Db.ConnectionString))
            {
                con.Open();
                using (SqlCommand check = new SqlCommand("SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'ADMINISTRATOR'", con))
                {
                    if ((int)check.ExecuteScalar() > 0) return;     // the tables are already there
                }

                // All or nothing: if one part fails, no half-made tables are left behind
                using (SqlTransaction transaction = con.BeginTransaction())
                {
                    foreach (string part in SplitScript(File.ReadAllText(scriptPath)))
                    {
                        using (SqlCommand cmd = new SqlCommand(part, con, transaction)) cmd.ExecuteNonQuery();
                    }
                    transaction.Commit();
                }
            }
        }

        private static void CreateDatabase(SqlConnectionStringBuilder settings)
        {
            // The name comes from our own Web.config, never from the user
            string name = settings.InitialCatalog;
            SqlConnectionStringBuilder master = new SqlConnectionStringBuilder(settings.ConnectionString);
            master.InitialCatalog = "master";

            using (SqlConnection con = new SqlConnection(master.ConnectionString))
            using (SqlCommand cmd = new SqlCommand("IF DB_ID('" + name + "') IS NULL CREATE DATABASE [" + name + "]", con))
            {
                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        // GO is a Visual Studio command, not SQL, so the script is cut at each GO line
        public static string[] SplitScript(string script)
        {
            string[] parts = Regex.Split(script, @"^\s*GO\s*$", RegexOptions.Multiline | RegexOptions.IgnoreCase);
            return Array.FindAll(parts, part => part.Trim() != "");
        }
    }
}