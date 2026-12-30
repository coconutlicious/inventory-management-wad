using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace inventory_department.OrderModule___tima
{
    public partial class PurchaseOrders : Page
    {
        private const string ListSql =
            "SELECT v.*, v.Accepted * 100.0 / v.Quantity AS ReceivedRate FROM vw_OrderStatus v " +
            "WHERE (v.OrderNo LIKE @search OR v.SupplierName LIKE @search OR v.ItemName LIKE @search) " +
            "AND (@status = '' OR v.Status = @status)";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) LoadOrders();
        }

        // READ: get the orders from the database and show them
        private void LoadOrders()
        {
            DataTable dt = Db.GetTable(ListSql,
                new SqlParameter("@search", "%" + txtSearch.Text.Trim() + "%"),
                new SqlParameter("@status", ddlStatus.SelectedValue));

            decimal total = 0;
            foreach (DataRow row in dt.Rows) total += Convert.ToDecimal(row["Total"]);
            gvOrders.Columns[0].FooterText = dt.Rows.Count + " orders";
            gvOrders.Columns[5].FooterText = total.ToString("N2");

            dt.DefaultView.Sort = (ViewState["Sort"] == null) ? "OrderNo DESC" : ViewState["Sort"].ToString();
            gvOrders.DataSource = dt.DefaultView;
            gvOrders.DataBind();
        }

        // DELETE: the SQL checks again that the order is a draft with no receipts
        protected void gvOrders_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int orderId = (int)gvOrders.DataKeys[e.RowIndex].Value;
            SiteMaster master = (SiteMaster)Master;
            const string sql = "DELETE FROM PURCHASE_ORDER WHERE OrderID = @id AND Status = 'Draft' " +
                "AND NOT EXISTS (SELECT 1 FROM STOCK_RECEIPT r WHERE r.OrderID = @id)";
            try
            {
                using (SqlConnection con = new SqlConnection(Db.ConnectionString))
                using (SqlCommand cmd = new SqlCommand(sql, con))
                {
                    cmd.Parameters.AddWithValue("@id", orderId);
                    con.Open();
                    int rows = cmd.ExecuteNonQuery();
                    if (rows == 1) master.ShowMessage("Draft order deleted.", true);
                    else master.ShowMessage("Only draft orders with no receipts can be deleted.", false);
                }
            }
            catch (SqlException)
            {
                master.ShowMessage("The order could not be deleted. Please try again.", false);
            }
            LoadOrders();
        }

        protected void btnApply_Click(object sender, EventArgs e)
        {
            gvOrders.PageIndex = 0;
            LoadOrders();
        }

        // First click sorts A to Z, second click sorts Z to A
        protected void gvOrders_Sorting(object sender, GridViewSortEventArgs e)
        {
            string ascending = e.SortExpression + " ASC";
            bool alreadyAscending = ViewState["Sort"] != null && ViewState["Sort"].ToString() == ascending;
            ViewState["Sort"] = alreadyAscending ? e.SortExpression + " DESC" : ascending;
            LoadOrders();
        }

        protected void gvOrders_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvOrders.PageIndex = e.NewPageIndex;
            LoadOrders();
        }
    }

}