using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace inventory_department.IssueModule_aleeya
{
    public partial class StockIssues : Page
    {
        // The centre's other departments. The issue form uses this list too.
        public static readonly string[] Departments =
        {
            "Visitor Services", "Venue Booking", "Event Operations", "Ticketing", "Catering", "Equipment Rental", "Lodging",
            "Transport", "Parking", "Maintenance", "Sports Services", "Training", "Customer Support", "Staff Services"
        };

        // BalanceBefore = opening + receipts up to the issue date - earlier issues
        private const string ListSql =
            "SELECT x.*, x.Quantity * 100.0 / NULLIF(x.BalanceBefore, 0) AS StockUsed FROM (" +
            "SELECT s.IssueID, s.IssueNo, i.ItemName, s.Department, s.IssueDate, s.Quantity, s.Quantity * i.UnitCost AS IssueValue, " +
            "i.OpeningQuantity + ISNULL((SELECT SUM(r.QuantityReceived - r.QuantityDamaged) FROM STOCK_RECEIPT r " +
            "JOIN PURCHASE_ORDER o ON o.OrderID = r.OrderID WHERE o.ItemID = s.ItemID AND r.ReceiptDate <= s.IssueDate), 0) " +
            "- ISNULL((SELECT SUM(e.Quantity) FROM STOCK_ISSUE e WHERE e.ItemID = s.ItemID " +
            "AND (e.IssueDate < s.IssueDate OR (e.IssueDate = s.IssueDate AND e.IssueID < s.IssueID))), 0) AS BalanceBefore " +
            "FROM STOCK_ISSUE s JOIN STOCK_ITEM i ON i.ItemID = s.ItemID) x " +
            "WHERE (x.IssueNo LIKE @search OR x.ItemName LIKE @search) AND (@department = '' OR x.Department = @department) " +
            "AND x.IssueDate BETWEEN @from AND @to";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            ddlDepartment.Items.Add(new ListItem("All departments", ""));
            foreach (string department in Departments) ddlDepartment.Items.Add(department);
            LoadIssues();
        }

        // READ: get the issues from the database and show them
        private void LoadIssues()
        {
            // An empty date box means "no limit"
            DateTime from, to;
            if (!DateTime.TryParse(txtFrom.Text, out from)) from = new DateTime(2000, 1, 1);
            if (!DateTime.TryParse(txtTo.Text, out to)) to = new DateTime(2100, 1, 1);

            DataTable dt = Db.GetTable(ListSql,
                new SqlParameter("@search", "%" + txtSearch.Text.Trim() + "%"),
                new SqlParameter("@department", ddlDepartment.SelectedValue),
                new SqlParameter("@from", from),
                new SqlParameter("@to", to));

            int quantity = 0;
            decimal value = 0;
            foreach (DataRow row in dt.Rows)
            {
                quantity += (int)row["Quantity"];
                value += Convert.ToDecimal(row["IssueValue"]);
            }
            gvIssues.Columns[0].FooterText = dt.Rows.Count + " issues";
            gvIssues.Columns[4].FooterText = quantity.ToString();
            gvIssues.Columns[6].FooterText = value.ToString("N2");

            dt.DefaultView.Sort = (ViewState["Sort"] == null) ? "IssueDate DESC, IssueNo DESC" : ViewState["Sort"].ToString();
            gvIssues.DataSource = dt.DefaultView;
            gvIssues.DataBind();
        }

        // DELETE: the balance is calculated from the records, so the quantity goes back into stock by itself
        protected void gvIssues_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int issueId = (int)gvIssues.DataKeys[e.RowIndex].Value;
            SiteMaster master = (SiteMaster)Master;
            try
            {
                using (SqlConnection con = new SqlConnection(Db.ConnectionString))
                using (SqlCommand cmd = new SqlCommand("DELETE FROM STOCK_ISSUE WHERE IssueID = @id", con))
                {
                    cmd.Parameters.AddWithValue("@id", issueId);
                    con.Open();
                    int rows = cmd.ExecuteNonQuery();
                    if (rows == 1) master.ShowMessage("Issue deleted. The quantity is back in stock.", true);
                    else master.ShowMessage("This issue was already deleted.", false);
                }
            }
            catch (SqlException)
            {
                master.ShowMessage("The issue could not be deleted. Please try again.", false);
            }
            LoadIssues();
        }

        protected void btnApply_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            gvIssues.PageIndex = 0;
            LoadIssues();
        }

        // First click sorts A to Z, second click sorts Z to A
        protected void gvIssues_Sorting(object sender, GridViewSortEventArgs e)
        {
            string ascending = e.SortExpression + " ASC";
            bool alreadyAscending = ViewState["Sort"] != null && ViewState["Sort"].ToString() == ascending;
            ViewState["Sort"] = alreadyAscending ? e.SortExpression + " DESC" : ascending;
            LoadIssues();
        }

        protected void gvIssues_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvIssues.PageIndex = e.NewPageIndex;
            LoadIssues();
        }
    }
}