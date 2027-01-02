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
    public partial class StockItemForm : System.Web.UI.Page
    {
        // These stay in ViewState between postbacks. ItemId 0 means a new item.
        private int ItemId { get { return (int)(ViewState["ItemId"] ?? 0); } set { ViewState["ItemId"] = value; } }
        private int Received { get { return (int)(ViewState["Received"] ?? 0); } set { ViewState["Received"] = value; } }
        private int Issued { get { return (int)(ViewState["Issued"] ?? 0); } set { ViewState["Issued"] = value; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            int id;
            if (int.TryParse(Request.QueryString["id"], out id)) LoadItem(id);
            else txtCode.Text = Db.NextNumber("STOCK_ITEM", "ItemCode", "ITM", 3);
            Calculate();
        }

        // READ: fill the form with one item
        private void LoadItem(int id)
        {
            DataTable dt = Db.GetTable("SELECT * FROM vw_StockBalance WHERE ItemID = @id", new SqlParameter("@id", id));
            if (dt.Rows.Count == 0) { Response.Redirect("StockItems.aspx"); return; }

            DataRow row = dt.Rows[0];
            ItemId = id;
            Received = Convert.ToInt32(row["Received"]);
            Issued = Convert.ToInt32(row["Issued"]);
            litTitle.Text = "Edit stock item";
            btnSave.Text = "Save changes";
            txtCode.Text = row["ItemCode"].ToString();
            txtName.Text = row["ItemName"].ToString();
            ddlCategory.SelectedValue = row["Category"].ToString();
            ddlUnit.SelectedValue = row["Unit"].ToString();
            txtCost.Text = Convert.ToDecimal(row["UnitCost"]).ToString("0.00");
            txtOpening.Text = row["OpeningQuantity"].ToString();
            txtReorder.Text = row["ReorderLevel"].ToString();
            ddlRecordStatus.SelectedValue = row["RecordStatus"].ToString();
        }

        protected void Recalculate(object sender, EventArgs e)
        {
            Calculate();
        }

        // CALCULATION: balance = opening + accepted receipts - issues
        private void Calculate()
        {
            int opening, reorder;
            decimal cost;
            int.TryParse(txtOpening.Text, out opening);     // an empty box counts as 0
            int.TryParse(txtReorder.Text, out reorder);
            decimal.TryParse(txtCost.Text, out cost);

            int balance = opening + Received - Issued;
            string status = Db.StockStatus(balance, reorder);

            lblOpening.Text = opening.ToString();
            lblReceived.Text = "+ " + Received;
            lblIssued.Text = "− " + Issued;
            lblBalance.Text = balance.ToString();
            lblValue.Text = "RM " + (balance * cost).ToString("N2");
            lblShare.Text = Db.Percent(balance, reorder).ToString("0.0") + "%";
            lblStatus.Text = status;
            lblStatus.CssClass = Db.BadgeClass(status);
        }

        // The balance must never go below 0
        protected void cvOpening_ServerValidate(object source, ServerValidateEventArgs args)
        {
            int opening;
            if (!int.TryParse(args.Value, out opening)) { args.IsValid = true; return; }   // RangeValidator reports this one

            // Read the totals again, because someone may have issued stock since this form was opened
            DataTable dt = Db.GetTable("SELECT Received, Issued FROM vw_StockBalance WHERE ItemID = @id", new SqlParameter("@id", ItemId));
            if (dt.Rows.Count > 0)
            {
                Received = Convert.ToInt32(dt.Rows[0]["Received"]);
                Issued = Convert.ToInt32(dt.Rows[0]["Issued"]);
            }
            args.IsValid = opening + Received - Issued >= 0;
        }

        // CREATE and UPDATE
        protected void btnSave_Click(object sender, EventArgs e)
        {
            Calculate();
            if (!Page.IsValid) return;

            string sql;
            if (ItemId == 0)
            {
                txtCode.Text = Db.NextNumber("STOCK_ITEM", "ItemCode", "ITM", 3);
                sql = "INSERT INTO STOCK_ITEM (ItemCode, ItemName, Category, Unit, UnitCost, OpeningQuantity, ReorderLevel, RecordStatus) " +
                      "VALUES (@code, @name, @category, @unit, @cost, @opening, @reorder, @status)";
            }
            else
            {
                sql = "UPDATE STOCK_ITEM SET ItemName = @name, Category = @category, Unit = @unit, UnitCost = @cost, " +
                      "OpeningQuantity = @opening, ReorderLevel = @reorder, RecordStatus = @status WHERE ItemID = @id";
            }

            try
            {
                using (SqlConnection con = new SqlConnection(Db.ConnectionString))
                using (SqlCommand cmd = new SqlCommand(sql, con))
                {
                    cmd.Parameters.AddWithValue("@id", ItemId);
                    cmd.Parameters.AddWithValue("@code", txtCode.Text);
                    cmd.Parameters.AddWithValue("@name", txtName.Text.Trim());
                    cmd.Parameters.AddWithValue("@category", ddlCategory.SelectedValue);
                    cmd.Parameters.AddWithValue("@unit", ddlUnit.SelectedValue);
                    cmd.Parameters.AddWithValue("@cost", Convert.ToDecimal(txtCost.Text));
                    cmd.Parameters.AddWithValue("@opening", Convert.ToInt32(txtOpening.Text));
                    cmd.Parameters.AddWithValue("@reorder", Convert.ToInt32(txtReorder.Text));
                    cmd.Parameters.AddWithValue("@status", ddlRecordStatus.SelectedValue);
                    con.Open();
                    cmd.ExecuteNonQuery();
                }
            }
            catch (SqlException ex)
            {
                // 2627 = the value already exists in a UNIQUE column
                string message = (ex.Number == 2627) ? "An item with this name already exists." : "The item could not be saved. Please try again.";
                ((SiteMaster)Master).ShowMessage(message, false);
                return;
            }

            Session["Message"] = "Item " + txtCode.Text + " saved.";
            Response.Redirect("StockItems.aspx");
        }
    }
}
