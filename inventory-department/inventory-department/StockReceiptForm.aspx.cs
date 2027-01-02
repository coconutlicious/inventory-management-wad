using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace inventory_department
{
    public partial class StockReceiptForm : Page
    {
        // ReceiptId 0 means a new receipt. OldAccepted is what this receipt added to stock before editing.
        private int ReceiptId { get { return (int)(ViewState["ReceiptId"] ?? 0); } set { ViewState["ReceiptId"] = value; } }
        private int OldAccepted { get { return (int)(ViewState["OldAccepted"] ?? 0); } set { ViewState["OldAccepted"] = value; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            int id;
            if (int.TryParse(Request.QueryString["id"], out id)) LoadReceipt(id);
            else NewReceipt();
            Calculate();
        }

        private void NewReceipt()
        {
            txtNumber.Text = Db.NextNumber("STOCK_RECEIPT", "ReceiptNo", "GRN", 4);
            txtDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            txtDamaged.Text = "0";
            txtReceivedBy.Text = Session["FullName"].ToString();

            // Only orders that are still waiting for stock
            ddlOrder.Items.Add(new ListItem("-- Select an order --", ""));
            DataTable dt = Db.GetTable("SELECT OrderID, OrderNo, ItemName FROM vw_OrderStatus WHERE Status IN ('Ordered', 'Part received') ORDER BY OrderNo");
            foreach (DataRow row in dt.Rows)
                ddlOrder.Items.Add(new ListItem(row["OrderNo"] + ", " + row["ItemName"], row["OrderID"].ToString()));
        }

        // READ: fill the form with one receipt
        private void LoadReceipt(int id)
        {
            DataTable dt = Db.GetTable(
                "SELECT r.*, v.OrderNo, v.ItemName, a.FullName FROM STOCK_RECEIPT r JOIN vw_OrderStatus v ON v.OrderID = r.OrderID " +
                "JOIN ADMINISTRATOR a ON a.AdminID = r.AdminID WHERE r.ReceiptID = @id", new SqlParameter("@id", id));
            if (dt.Rows.Count == 0) { Response.Redirect("StockReceipt.aspx"); return; }

            DataRow row = dt.Rows[0];
            ReceiptId = id;
            OldAccepted = (int)row["QuantityReceived"] - (int)row["QuantityDamaged"];
            litTitle.Text = "Edit receipt";
            btnSave.Text = "Save changes";
            txtNumber.Text = row["ReceiptNo"].ToString();
            ddlOrder.Items.Add(new ListItem(row["OrderNo"] + ", " + row["ItemName"], row["OrderID"].ToString()));
            ddlOrder.Enabled = false;      // a receipt always stays with its own order
            txtDate.Text = Convert.ToDateTime(row["ReceiptDate"]).ToString("yyyy-MM-dd");
            txtNote.Text = row["DeliveryNoteNo"].ToString();
            txtReceived.Text = row["QuantityReceived"].ToString();
            txtDamaged.Text = row["QuantityDamaged"].ToString();
            txtReceivedBy.Text = row["FullName"].ToString();
            txtRemarks.Text = row["Remarks"].ToString();
        }

        // The chosen order with its item balance, or null if no order is chosen
        private DataRow GetOrder()
        {
            if (ddlOrder.SelectedValue == "") return null;
            DataTable dt = Db.GetTable("SELECT v.*, b.Balance FROM vw_OrderStatus v JOIN vw_StockBalance b ON b.ItemID = v.ItemID WHERE v.OrderID = @id",
                new SqlParameter("@id", Convert.ToInt32(ddlOrder.SelectedValue)));
            return dt.Rows.Count == 0 ? null : dt.Rows[0];
        }

        protected void Recalculate(object sender, EventArgs e)
        {
            Calculate();
        }

        // CALCULATION: accepted = received - damaged
        private void Calculate()
        {
            int received, damaged;
            int.TryParse(txtReceived.Text, out received);     // an empty box counts as 0
            int.TryParse(txtDamaged.Text, out damaged);
            int accepted = received - damaged;

            int ordered = 0, acceptedBefore = 0;
            decimal unitPrice = 0;
            DataRow order = GetOrder();
            if (order != null)
            {
                ordered = (int)order["Quantity"];
                acceptedBefore = Convert.ToInt32(order["Accepted"]) - OldAccepted;
                unitPrice = Convert.ToDecimal(order["UnitPrice"]);
            }

            lblRemaining.Text = (ordered - acceptedBefore).ToString();
            lblReceived.Text = received.ToString();
            lblDamaged.Text = "− " + damaged;
            lblAccepted.Text = accepted.ToString();
            lblRate.Text = Db.Percent(accepted, received).ToString("0.0") + "%";
            lblCost.Text = "RM " + (accepted * unitPrice).ToString("N2");
            lblProgress.Text = Db.Percent(acceptedBefore + accepted, ordered).ToString("0.0") + "%";
        }

        protected void cvDate_ServerValidate(object source, ServerValidateEventArgs args)
        {
            DateTime date;
            DataRow order = GetOrder();
            args.IsValid = DateTime.TryParse(args.Value, out date) && date <= DateTime.Today
                && (order == null || date >= Convert.ToDateTime(order["OrderDate"]));
        }

        // CREATE and UPDATE
        protected void btnSave_Click(object sender, EventArgs e)
        {
            Calculate();
            if (!Page.IsValid) return;

            SiteMaster master = (SiteMaster)Master;
            DataRow order = GetOrder();
            string status = (order == null) ? "" : order["Status"].ToString();
            if (order == null || status == "Draft" || status == "Cancelled")
            {
                master.ShowMessage("This order can no longer receive stock.", false);
                return;
            }

            int received = Convert.ToInt32(txtReceived.Text);
            int damaged = Convert.ToInt32(txtDamaged.Text);
            int accepted = received - damaged;
            int remaining = (int)order["Quantity"] - (Convert.ToInt32(order["Accepted"]) - OldAccepted);

            if (accepted > remaining)
            {
                master.ShowMessage("Only " + remaining + " still to receive on this order.", false);
                return;
            }
            if (Convert.ToInt32(order["Balance"]) - OldAccepted + accepted < 0)
            {
                master.ShowMessage("The accepted quantity is too low because some of this stock was already issued.", false);
                return;
            }

            string sql;
            if (ReceiptId == 0)
            {
                txtNumber.Text = Db.NextNumber("STOCK_RECEIPT", "ReceiptNo", "GRN", 4);
                sql = "INSERT INTO STOCK_RECEIPT (ReceiptNo, OrderID, AdminID, ReceiptDate, DeliveryNoteNo, QuantityReceived, QuantityDamaged, Remarks) " +
                      "VALUES (@number, @order, @admin, @date, @note, @received, @damaged, @remarks)";
            }
            else
            {
                sql = "UPDATE STOCK_RECEIPT SET ReceiptDate = @date, DeliveryNoteNo = @note, QuantityReceived = @received, " +
                      "QuantityDamaged = @damaged, Remarks = @remarks WHERE ReceiptID = @id";
            }

            try
            {
                using (SqlConnection con = new SqlConnection(Db.ConnectionString))
                using (SqlCommand cmd = new SqlCommand(sql, con))
                {
                    cmd.Parameters.AddWithValue("@id", ReceiptId);
                    cmd.Parameters.AddWithValue("@number", txtNumber.Text);
                    cmd.Parameters.AddWithValue("@order", (int)order["OrderID"]);
                    cmd.Parameters.AddWithValue("@admin", (int)Session["AdminID"]);
                    cmd.Parameters.AddWithValue("@date", Convert.ToDateTime(txtDate.Text));
                    cmd.Parameters.AddWithValue("@note", txtNote.Text.Trim());
                    cmd.Parameters.AddWithValue("@received", received);
                    cmd.Parameters.AddWithValue("@damaged", damaged);
                    cmd.Parameters.AddWithValue("@remarks", txtRemarks.Text.Trim());
                    con.Open();
                    cmd.ExecuteNonQuery();
                }
                Db.UpdateOrderStatus((int)order["OrderID"]);
            }
            catch (SqlException)
            {
                master.ShowMessage("The receipt could not be saved. Please try again.", false);
                return;
            }

            Session["Message"] = "Receipt " + txtNumber.Text + " saved. Stock balance updated.";
            Response.Redirect("StockReceipt.aspx");
        }
    }
}
