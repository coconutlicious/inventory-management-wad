using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace inventory_department
{
    public partial class LowStockReport : Page
    {
        // OnOrder = ordered but not received yet
        private const string ReportSql =
            "SELECT b.ItemID, b.ItemName, b.Category, b.UnitCost, b.Balance, b.ReorderLevel, " +
            "ISNULL((SELECT SUM(v.Quantity - v.Accepted) FROM vw_OrderStatus v WHERE v.ItemID = b.ItemID AND v.Status IN ('Ordered', 'Part received')), 0) AS OnOrder " +
            "FROM vw_StockBalance b WHERE b.RecordStatus = 'Active' AND b.Balance <= b.ReorderLevel AND (@category = '' OR b.Category = @category)";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) LoadReport();
        }

        protected void btnApply_Click(object sender, EventArgs e)
        {
            LoadReport();
        }

        private void LoadReport()
        {
            DataTable dt = Db.GetTable(ReportSql, new SqlParameter("@category", ddlCategory.SelectedValue));
            dt.Columns.Add("StockStatus", typeof(string));
            dt.Columns.Add("Suggested", typeof(int));
            dt.Columns.Add("EstimatedCost", typeof(decimal));
            dt.Columns.Add("Share", typeof(decimal));

            // CALCULATION: suggested = (reorder level x 2) - balance - on order, never below 0
            decimal totalCost = 0;
            foreach (DataRow row in dt.Rows)
            {
                int balance = Convert.ToInt32(row["Balance"]);
                int reorder = Convert.ToInt32(row["ReorderLevel"]);
                int suggested = Math.Max(0, reorder * 2 - balance - Convert.ToInt32(row["OnOrder"]));
                decimal cost = suggested * Convert.ToDecimal(row["UnitCost"]);
                row["StockStatus"] = Db.StockStatus(balance, reorder);
                row["Suggested"] = suggested;
                row["EstimatedCost"] = cost;
                row["Share"] = Db.Percent(balance, reorder);
                totalCost += cost;
            }

            lblSummary.Text = dt.Rows.Count + " items are at or below their reorder level on " + DateTime.Today.ToString("d MMMM yyyy");
            gvReport.Columns[0].FooterText = "Total";
            gvReport.Columns[6].FooterText = totalCost.ToString("N2");
            dt.DefaultView.Sort = ddlSort.SelectedValue;
            gvReport.DataSource = dt.DefaultView;
            gvReport.DataBind();
        }
    }
}