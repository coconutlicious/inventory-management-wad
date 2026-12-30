using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace inventory_department
{
    // Shared by all four modules
    public static class Db
    {
        // Read from Web.config, so only one line changes when we move to the hosting server
        public static string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["StokMart"].ConnectionString; }
        }

        // Runs a SELECT and returns the rows as a table
        public static DataTable GetTable(string sql, params SqlParameter[] parameters)
        {
            using (SqlConnection con = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand(sql, con))
            using (SqlDataAdapter da = new SqlDataAdapter(cmd))
            {
                foreach (SqlParameter p in parameters) cmd.Parameters.Add(p);
                DataTable dt = new DataTable();
                da.Fill(dt);
                return dt;
            }
        }

        // Next running number, e.g. NextNumber("STOCK_ISSUE", "IssueNo", "ISS", 4) gives ISS-0047.
        // The table and column names come from our own code, never from the user.
        public static string NextNumber(string table, string column, string prefix, int digits)
        {
            DataTable dt = GetTable("SELECT ISNULL(MAX(CAST(REPLACE(" + column + ", '" + prefix + "-', '') AS int)), 0) + 1 AS NextNo FROM " + table);
            int next = (int)dt.Rows[0]["NextNo"];
            return prefix + "-" + next.ToString(new string('0', digits));
        }

        // Sets an order to Ordered, Part received or Completed after its receipts or quantity change
        public static void UpdateOrderStatus(int orderId)
        {
            const string sql = "UPDATE PURCHASE_ORDER SET Status = " +
                "CASE WHEN (SELECT v.Accepted FROM vw_OrderStatus v WHERE v.OrderID = @id) >= Quantity THEN 'Completed' " +
                "WHEN (SELECT v.Accepted FROM vw_OrderStatus v WHERE v.OrderID = @id) > 0 THEN 'Part received' " +
                "ELSE 'Ordered' END " +
                "WHERE OrderID = @id AND Status NOT IN ('Draft', 'Cancelled')";
            using (SqlConnection con = new SqlConnection(ConnectionString))
            using (SqlCommand cmd = new SqlCommand(sql, con))
            {
                cmd.Parameters.AddWithValue("@id", orderId);
                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        public static string StockStatus(int balance, int reorderLevel)
        {
            if (balance <= 0) return "Out of stock";
            if (balance <= reorderLevel) return "Low";
            return "In stock";
        }

        // Colour of the status label
        public static string BadgeClass(string status)
        {
            switch (status)
            {
                case "In stock":
                case "Completed": return "badge badge-ok";
                case "Low": return "badge badge-low";
                case "Out of stock":
                case "Cancelled": return "badge badge-out";
                case "Ordered":
                case "Part received": return "badge badge-part";
                default: return "badge badge-draft";
            }
        }

        public static decimal Percent(decimal part, decimal whole)
        {
            if (whole == 0) return 0;
            return part / whole * 100;
        }
    }
}