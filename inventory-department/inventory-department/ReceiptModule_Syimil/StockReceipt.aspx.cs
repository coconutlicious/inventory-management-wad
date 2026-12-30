using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace inventory_department.ReceiptModule_Syimil
{
    public partial class StockReceipts : Page
    {
        private const string ListSql =
            "SELECT r.ReceiptID, r.ReceiptNo, o.OrderNo, i.ItemName, r.ReceiptDate, r.QuantityReceived, r.QuantityDamaged, " +
            "r.QuantityReceived - r.QuantityDamaged AS Accepted, " +
            "(r.QuantityReceived - r.QuantityDamaged) * 100.0 / r.QuantityReceived AS AcceptRate, " +
            "(r.QuantityReceived - r.QuantityDamaged) * o.UnitPrice AS Cost " +
            "FROM STOCK_RECEIPT r JOIN PURCHASE_ORDER o ON o.OrderID = r.OrderID JOIN STOCK_ITEM i ON i.ItemID = o.ItemID " +
            "WHERE (r.ReceiptNo LIKE @search OR o.OrderNo LIKE @search OR i.ItemName LIKE @search) " +
            "AND r.ReceiptDate BETWEEN @from AND @to";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) LoadReceipts();
        }

        // READ: get the receipts from the database and show them
        private void LoadReceipts()
        {
            // An empty date box means "no limit"
            DateTime from, to;
            if (!DateTime.TryParse(txtFrom.Text, out from)) from = new DateTime(2000, 1, 1);
            if (!DateTime.TryParse(txtTo.Text, out to)) to = new DateTime(2100, 1, 1);

            DataTable dt = Db.GetTable(ListSql,
                new SqlParameter("@search", "%" + txtSearch.Text.Trim() + "%"),
                new SqlParameter("@from", from),
                new SqlParameter("@to", to));

            int received = 0, damaged = 0;
            decimal cost = 0;
            foreach (DataRow row in dt.Rows)
            {
                received += (int)row["QuantityReceived"];
                damaged += (int)row["QuantityDamaged"];
                cost += Convert.ToDecimal(row["Cost"]);
            }
            gvReceipts.Columns[0].FooterText = dt.Rows.Count + " receipts";
            gvReceipts.Columns[4].FooterText = received.ToString();
            gvReceipts.Columns[5].FooterText = damaged.ToString();
            gvReceipts.Columns[6].FooterText = (received - damaged).ToString();
            gvReceipts.Columns[7].FooterText = Db.Percent(received - damaged, received).ToString("0.0") + "%";
            gvReceipts.Columns[8].FooterText = cost.ToString("N2");

            dt.DefaultView.Sort = (ViewState["Sort"] == null) ? "ReceiptDate DESC, ReceiptNo DESC" : ViewState["Sort"].ToString();
            gvReceipts.DataSource = dt.DefaultView;
            gvReceipts.DataBind();
        }

        // DELETE: only if the stock from this receipt has not been issued yet
        protected void gvReceipts_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int receiptId = (int)gvReceipts.DataKeys[e.RowIndex].Value;
            SiteMaster master = (SiteMaster)Master;

            DataTable dt = Db.GetTable(
                "SELECT r.OrderID, r.QuantityReceived - r.QuantityDamaged AS Accepted, b.Balance FROM STOCK_RECEIPT r " +
                "JOIN PURCHASE_ORDER o ON o.OrderID = r.OrderID JOIN vw_StockBalance b ON b.ItemID = o.ItemID WHERE r.ReceiptID = @id",
                new SqlParameter("@id", receiptId));

            if (dt.Rows.Count == 0)
            {
                master.ShowMessage("This receipt was already deleted.", false);
            }
            else if (Convert.ToInt32(dt.Rows[0]["Balance"]) < Convert.ToInt32(dt.Rows[0]["Accepted"]))
            {
                master.ShowMessage("This receipt cannot be deleted because its stock has already been issued.", false);
            }
            else
            {
                try
                {
                    using (SqlConnection con = new SqlConnection(Db.ConnectionString))
                    using (SqlCommand cmd = new SqlCommand("DELETE FROM STOCK_RECEIPT WHERE ReceiptID = @id", con))
                    {
                        cmd.Parameters.AddWithValue("@id", receiptId);
                        con.Open();
                        cmd.ExecuteNonQuery();
                    }
                    Db.UpdateOrderStatus((int)dt.Rows[0]["OrderID"]);
                    master.ShowMessage("Receipt deleted. The stock balance and purchase order are updated.", true);
                }
                catch (SqlException)
                {
                    master.ShowMessage("The receipt could not be deleted. Please try again.", false);
                }
            }
            LoadReceipts();
        }

        protected void btnApply_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            gvReceipts.PageIndex = 0;
            LoadReceipts();
        }

        // First click sorts A to Z, second click sorts Z to A
        protected void gvReceipts_Sorting(object sender, GridViewSortEventArgs e)
        {
            string ascending = e.SortExpression + " ASC";
            bool alreadyAscending = ViewState["Sort"] != null && ViewState["Sort"].ToString() == ascending;
            ViewState["Sort"] = alreadyAscending ? e.SortExpression + " DESC" : ascending;
            LoadReceipts();
        }

        protected void gvReceipts_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvReceipts.PageIndex = e.NewPageIndex;
            LoadReceipts();
        }
    }
}===============================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv=vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv=======================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================================vv=