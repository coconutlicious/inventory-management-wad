using System;
using System.Data.SqlClient;
using System.Data;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace inventory_department.ItemModule___alysa
{
    public partial class StockItems : System.Web.UI.Page
    {
        // RecordCount = how many orders and issues use the item (receipts always belong to an order)
        private const string ListSql =
            "SELECT * FROM (SELECT b.*, b.Balance * b.UnitCost AS StockValue, " +
            "CASE WHEN b.RecordStatus = 'Inactive' THEN 'Inactive' WHEN b.Balance <= 0 THEN 'Out of stock' " +
            "WHEN b.Balance <= b.ReorderLevel THEN 'Low' ELSE 'In stock' END AS StockStatus, " +
            "(SELECT COUNT(*) FROM PURCHASE_ORDER o WHERE o.ItemID = b.ItemID) + (SELECT COUNT(*) FROM STOCK_ISSUE s WHERE s.ItemID = b.ItemID) AS RecordCount " +
            "FROM vw_StockBalance b) x " +
            "WHERE (x.ItemCode LIKE @search OR x.ItemName LIKE @search) " +
            "AND (@category = '' OR x.Category = @category) AND (@status = '' OR x.StockStatus = @status)";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) LoadItems();
        }

        // READ: get the items from the database and show them
        private void LoadItems()
        {
            DataTable dt = Db.GetTable(ListSql,
                new SqlParameter("@search", "%" + txtSearch.Text.Trim() + "%"),
                new SqlParameter("@category", ddlCategory.SelectedValue),
                new SqlParameter("@status", ddlStatus.SelectedValue));

            decimal totalValue = 0;
            foreach (DataRow row in dt.Rows) totalValue += Convert.ToDecimal(row["StockValue"]);
            gvItems.Columns[0].FooterText = dt.Rows.Count + " items";
            gvItems.Columns[6].FooterText = totalValue.ToString("N2");

            dt.DefaultView.Sort = (ViewState["Sort"] == null) ? "ItemCode ASC" : ViewState["Sort"].ToString();
            gvItems.DataSource = dt.DefaultView;
            gvItems.DataBind();
        }

        // Question shown before deleting. It depends on whether the item is already used.
        protected string ConfirmText(int recordCount)
        {
            if (recordCount > 0) return "return confirm('This item has records, so it cannot be deleted. Make it inactive instead?');";
            return "return confirm('Delete this item for good?');";
        }

        // DELETE: remove an unused item, or make a used item inactive so its history stays
        protected void gvItems_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int itemId = (int)gvItems.DataKeys[e.RowIndex].Value;
            SiteMaster master = (SiteMaster)Master;

            DataTable used = Db.GetTable("SELECT (SELECT COUNT(*) FROM PURCHASE_ORDER WHERE ItemID = @id) + (SELECT COUNT(*) FROM STOCK_ISSUE WHERE ItemID = @id) AS RecordCount",
                new SqlParameter("@id", itemId));
            bool hasRecords = Convert.ToInt32(used.Rows[0]["RecordCount"]) > 0;

            string sql = hasRecords
                ? "UPDATE STOCK_ITEM SET RecordStatus = 'Inactive' WHERE ItemID = @id"
                : "DELETE FROM STOCK_ITEM WHERE ItemID = @id";
            try
            {
                using (SqlConnection con = new SqlConnection(Db.ConnectionString))
                using (SqlCommand cmd = new SqlCommand(sql, con))
                {
                    cmd.Parameters.AddWithValue("@id", itemId);
                    con.Open();
                    cmd.ExecuteNonQuery();
                }
                master.ShowMessage(hasRecords ? "Item is now inactive. Its past records are kept." : "Item deleted.", true);
            }
            catch (SqlException)
            {
                master.ShowMessage("The item could not be deleted. Please try again.", false);
            }
            LoadItems();
        }

        protected void btnApply_Click(object sender, EventArgs e)
        {
            gvItems.PageIndex = 0;
            LoadItems();
        }

        // First click sorts A to Z, second click sorts Z to A
        protected void gvItems_Sorting(object sender, GridViewSortEventArgs e)
        {
            string ascending = e.SortExpression + " ASC";
            bool alreadyAscending = ViewState["Sort"] != null && ViewState["Sort"].ToString() == ascending;
            ViewState["Sort"] = alreadyAscending ? e.SortExpression + " DESC" : ascending;
            LoadItems();
        }

        protected void gvItems_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvItems.PageIndex = e.NewPageIndex;
            LoadItems();
        }
    }
}
