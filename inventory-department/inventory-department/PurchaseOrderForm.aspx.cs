using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;


namespace inventory_department.OrderModule___tima
{
    public partial class PurchaseOrderForm : Page
    {
        // OrderId 0 means a new order
        private int OrderId { get { return (int)(ViewState["OrderId"] ?? 0); } set { ViewState["OrderId"] = value; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            ddlSupplier.Items.Add(new ListItem("-- Select a supplier --", ""));
            foreach (DataRow row in Db.GetTable("SELECT SupplierID, SupplierName FROM SUPPLIER ORDER BY SupplierName").Rows)
                ddlSupplier.Items.Add(new ListItem(row["SupplierName"].ToString(), row["SupplierID"].ToString()));

            int id;
            if (int.TryParse(Request.QueryString["id"], out id)) LoadOrder(id);
            else NewOrder();
            Calculate();
        }

        // Active items only, plus the item already on this order
        private void LoadItemList(int currentItemId)
        {
            ddlItem.Items.Add(new ListItem("-- Select an item --", ""));
            DataTable dt = Db.GetTable("SELECT ItemID, ItemName FROM STOCK_ITEM WHERE RecordStatus = 'Active' OR ItemID = @current ORDER BY ItemName",
                new SqlParameter("@current", currentItemId));
            foreach (DataRow row in dt.Rows)
                ddlItem.Items.Add(new ListItem(row["ItemName"].ToString(), row["ItemID"].ToString()));
        }

        private void NewOrder()
        {
            LoadItemList(0);
            txtNumber.Text = Db.NextNumber("PURCHASE_ORDER", "OrderNo", "PO", 4);
            txtOrderDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            txtTax.Text = "10";

            // The Low-Stock Report sends the item and suggested quantity in the address
            int itemId, quantity;
            if (int.TryParse(Request.QueryString["item"], out itemId) && ddlItem.Items.FindByValue(itemId.ToString()) != null)
            {
                ddlItem.SelectedValue = itemId.ToString();
                DataTable dt = Db.GetTable("SELECT UnitCost FROM STOCK_ITEM WHERE ItemID = @id", new SqlParameter("@id", itemId));
                txtPrice.Text = Convert.ToDecimal(dt.Rows[0]["UnitCost"]).ToString("0.00");
                if (int.TryParse(Request.QueryString["quantity"], out quantity) && quantity > 0) txtQuantity.Text = quantity.ToString();
            }
        }

        private DataRow GetOrder(int id)
        {
            DataTable dt = Db.GetTable("SELECT * FROM vw_OrderStatus WHERE OrderID = @id", new SqlParameter("@id", id));
            return dt.Rows.Count == 0 ? null : dt.Rows[0];
        }

        // READ: fill the form with one order
        private void LoadOrder(int id)
        {
            DataRow row = GetOrder(id);
            if (row == null) { Response.Redirect("PurchaseOrders.aspx"); return; }

            OrderId = id;
            LoadItemList((int)row["ItemID"]);
            litTitle.Text = "Edit purchase order";
            btnSave.Text = "Save changes";
            txtNumber.Text = row["OrderNo"].ToString();
            ddlSupplier.SelectedValue = row["SupplierID"].ToString();
            ddlItem.SelectedValue = row["ItemID"].ToString();
            txtOrderDate.Text = Convert.ToDateTime(row["OrderDate"]).ToString("yyyy-MM-dd");
            txtExpected.Text = Convert.ToDateTime(row["ExpectedDelivery"]).ToString("yyyy-MM-dd");
            txtQuantity.Text = row["Quantity"].ToString();
            txtPrice.Text = Convert.ToDecimal(row["UnitPrice"]).ToString("0.00");
            txtTax.Text = Convert.ToDecimal(row["TaxRate"]).ToString("0.##");

            // Part received and Completed are set by the system, so they are not in the normal list
            string status = row["Status"].ToString();
            if (ddlStatus.Items.FindByValue(status) == null) ddlStatus.Items.Add(status);
            ddlStatus.SelectedValue = status;

            if (HasReceipts())
            {
                ddlItem.Enabled = false;
                ddlStatus.Enabled = false;
                lblLocked.Visible = true;
            }
            if (status == "Completed")
            {
                litTitle.Text = "View purchase order";
                pnlForm.Enabled = false;
                btnSave.Visible = false;
            }
        }

        private bool HasReceipts()
        {
            DataTable dt = Db.GetTable("SELECT COUNT(*) AS Total FROM STOCK_RECEIPT WHERE OrderID = @id", new SqlParameter("@id", OrderId));
            return Convert.ToInt32(dt.Rows[0]["Total"]) > 0;
        }

        // The discount depends on the subtotal
        private decimal GetDiscountRate(decimal subtotal)
        {
            if (subtotal >= 5000) return 5;
            if (subtotal >= 2000) return 3;
            return 0;
        }

        protected void Recalculate(object sender, EventArgs e)
        {
            Calculate();
        }

        // CALCULATION: total = subtotal - discount + tax
        private void Calculate()
        {
            int quantity;
            decimal price, taxRate;
            int.TryParse(txtQuantity.Text, out quantity);     // an empty box counts as 0
            decimal.TryParse(txtPrice.Text, out price);
            decimal.TryParse(txtTax.Text, out taxRate);

            decimal subtotal = quantity * price;
            decimal discountRate = GetDiscountRate(subtotal);
            decimal discount = Math.Round(subtotal * discountRate / 100, 2, MidpointRounding.AwayFromZero);
            decimal tax = Math.Round((subtotal - discount) * taxRate / 100, 2, MidpointRounding.AwayFromZero);

            int accepted = 0;
            DataRow order = GetOrder(OrderId);
            if (order != null) accepted = Convert.ToInt32(order["Accepted"]);

            lblSubtotal.Text = "RM " + subtotal.ToString("N2");
            lblDiscountRate.Text = discountRate + "%";
            lblDiscount.Text = "− RM " + discount.ToString("N2");
            lblTaxRate.Text = taxRate.ToString("0.##") + "%";
            lblTax.Text = "+ RM " + tax.ToString("N2");
            lblTotal.Text = "RM " + (subtotal - discount + tax).ToString("N2");
            lblReceived.Text = Db.Percent(accepted, quantity).ToString("0.0") + "%";
        }

        protected void cvOrderDate_ServerValidate(object source, ServerValidateEventArgs args)
        {
            DateTime date;
            args.IsValid = DateTime.TryParse(args.Value, out date) && date <= DateTime.Today;
            if (!args.IsValid || OrderId == 0) return;

            DataTable dt = Db.GetTable("SELECT MIN(ReceiptDate) AS FirstReceipt FROM STOCK_RECEIPT WHERE OrderID = @id", new SqlParameter("@id", OrderId));
            if (dt.Rows[0]["FirstReceipt"] != DBNull.Value) args.IsValid = date <= Convert.ToDateTime(dt.Rows[0]["FirstReceipt"]);
        }

        // CREATE and UPDATE
        protected void btnSave_Click(object sender, EventArgs e)
        {
            Calculate();
            if (!Page.IsValid) return;

            SiteMaster master = (SiteMaster)Master;
            int quantity = Convert.ToInt32(txtQuantity.Text);
            decimal price = Convert.ToDecimal(txtPrice.Text);
            int itemId = Convert.ToInt32(ddlItem.SelectedValue);
            string status = ddlStatus.SelectedValue;
            bool hasReceipts = false;

            string sql;
            if (OrderId == 0)
            {
                txtNumber.Text = Db.NextNumber("PURCHASE_ORDER", "OrderNo", "PO", 4);
                sql = "INSERT INTO PURCHASE_ORDER (OrderNo, SupplierID, ItemID, AdminID, OrderDate, ExpectedDelivery, Quantity, UnitPrice, DiscountRate, TaxRate, Status) " +
                      "VALUES (@number, @supplier, @item, @admin, @orderDate, @expected, @quantity, @price, @discount, @tax, @status)";
            }
            else
            {
                DataRow order = GetOrder(OrderId);
                if (order == null || order["Status"].ToString() == "Completed")
                {
                    master.ShowMessage("This order can no longer be changed.", false);
                    return;
                }
                hasReceipts = HasReceipts();
                if (hasReceipts)
                {
                    // Keep the item and status from the database
                    itemId = (int)order["ItemID"];
                    status = order["Status"].ToString();
                    int accepted = Convert.ToInt32(order["Accepted"]);
                    if (quantity < accepted)
                    {
                        master.ShowMessage("Quantity cannot be below the " + accepted + " already accepted.", false);
                        return;
                    }
                }
                sql = "UPDATE PURCHASE_ORDER SET SupplierID = @supplier, ItemID = @item, OrderDate = @orderDate, ExpectedDelivery = @expected, " +
                      "Quantity = @quantity, UnitPrice = @price, DiscountRate = @discount, TaxRate = @tax, Status = @status WHERE OrderID = @id";
            }

            try
            {
                using (SqlConnection con = new SqlConnection(Db.ConnectionString))
                using (SqlCommand cmd = new SqlCommand(sql, con))
                {
                    cmd.Parameters.AddWithValue("@id", OrderId);
                    cmd.Parameters.AddWithValue("@number", txtNumber.Text);
                    cmd.Parameters.AddWithValue("@supplier", Convert.ToInt32(ddlSupplier.SelectedValue));
                    cmd.Parameters.AddWithValue("@item", itemId);
                    cmd.Parameters.AddWithValue("@admin", (int)Session["AdminID"]);
                    cmd.Parameters.AddWithValue("@orderDate", Convert.ToDateTime(txtOrderDate.Text));
                    cmd.Parameters.AddWithValue("@expected", Convert.ToDateTime(txtExpected.Text));
                    cmd.Parameters.AddWithValue("@quantity", quantity);
                    cmd.Parameters.AddWithValue("@price", price);
                    cmd.Parameters.AddWithValue("@discount", GetDiscountRate(quantity * price));
                    cmd.Parameters.AddWithValue("@tax", Convert.ToDecimal(txtTax.Text));
                    cmd.Parameters.AddWithValue("@status", status);
                    con.Open();
                    cmd.ExecuteNonQuery();
                }
                if (hasReceipts) Db.UpdateOrderStatus(OrderId);     // a new quantity can complete the order
            }
            catch (SqlException)
            {
                master.ShowMessage("The order could not be saved. Please try again.", false);
                return;
            }

            Session["Message"] = "Order " + txtNumber.Text + " saved.";
            Response.Redirect("PurchaseOrders.aspx");
        }
    }

}