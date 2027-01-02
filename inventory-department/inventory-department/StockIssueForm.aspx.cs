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
    public partial class StockIssueForm : Page
    {
        // IssueId 0 means a new issue. The other two remember the record before editing.
        private int IssueId { get { return (int)(ViewState["IssueId"] ?? 0); } set { ViewState["IssueId"] = value; } }
        private int OldItemId { get { return (int)(ViewState["OldItemId"] ?? 0); } set { ViewState["OldItemId"] = value; } }
        private int OldQuantity { get { return (int)(ViewState["OldQuantity"] ?? 0); } set { ViewState["OldQuantity"] = value; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            // Set on every load, because "today" changes
            rvDate.MinimumValue = "2026-01-01";
            rvDate.MaximumValue = DateTime.Today.ToString("yyyy-MM-dd");
            if (IsPostBack) return;

            ddlDepartment.Items.Add(new ListItem("-- Select a department --", ""));
            foreach (string department in StockIssues.Departments) ddlDepartment.Items.Add(department);

            int id;
            if (int.TryParse(Request.QueryString["id"], out id)) LoadIssue(id);
            else
            {
                LoadItemList();
                txtNumber.Text = Db.NextNumber("STOCK_ISSUE", "IssueNo", "ISS", 4);
                txtDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            }
            Calculate();
        }

        // Active items only, plus the item already on this issue
        private void LoadItemList()
        {
            ddlItem.Items.Add(new ListItem("-- Select an item --", ""));
            DataTable dt = Db.GetTable("SELECT ItemID, ItemName FROM STOCK_ITEM WHERE RecordStatus = 'Active' OR ItemID = @old ORDER BY ItemName",
                new SqlParameter("@old", OldItemId));
            foreach (DataRow row in dt.Rows)
                ddlItem.Items.Add(new ListItem(row["ItemName"].ToString(), row["ItemID"].ToString()));
        }

        // READ: fill the form with one issue
        private void LoadIssue(int id)
        {
            DataTable dt = Db.GetTable("SELECT * FROM STOCK_ISSUE WHERE IssueID = @id", new SqlParameter("@id", id));
            if (dt.Rows.Count == 0) { Response.Redirect("StockIssues.aspx"); return; }

            DataRow row = dt.Rows[0];
            IssueId = id;
            OldItemId = (int)row["ItemID"];
            OldQuantity = (int)row["Quantity"];
            LoadItemList();
            litTitle.Text = "Edit stock issue";
            btnSave.Text = "Save changes";
            txtNumber.Text = row["IssueNo"].ToString();
            ddlItem.SelectedValue = row["ItemID"].ToString();
            ddlDepartment.SelectedValue = row["Department"].ToString();
            txtDate.Text = Convert.ToDateTime(row["IssueDate"]).ToString("yyyy-MM-dd");
            txtQuantity.Text = row["Quantity"].ToString();
            txtRequestedBy.Text = row["RequestedBy"].ToString();
            txtPurpose.Text = row["Purpose"].ToString();
        }

        // The chosen item, or null if no item is chosen
        private DataRow GetItem()
        {
            if (ddlItem.SelectedValue == "") return null;
            DataTable dt = Db.GetTable("SELECT * FROM vw_StockBalance WHERE ItemID = @id", new SqlParameter("@id", Convert.ToInt32(ddlItem.SelectedValue)));
            return dt.Rows.Count == 0 ? null : dt.Rows[0];
        }

        // How many can be issued. When editing, this issue's own quantity counts as still in stock.
        private int GetAvailable(DataRow item)
        {
            int available = Convert.ToInt32(item["Balance"]);
            if ((int)item["ItemID"] == OldItemId) available += OldQuantity;
            return available;
        }

        protected void Recalculate(object sender, EventArgs e)
        {
            Calculate();
        }

        // CALCULATION: balance after = in stock - quantity
        private void Calculate()
        {
            int quantity;
            int.TryParse(txtQuantity.Text, out quantity);     // an empty box counts as 0

            int available = 0, reorder = 0;
            decimal unitCost = 0;
            DataRow item = GetItem();
            if (item != null)
            {
                available = GetAvailable(item);
                reorder = (int)item["ReorderLevel"];
                unitCost = Convert.ToDecimal(item["UnitCost"]);
            }

            int after = available - quantity;
            string status = after < 0 ? "Not enough stock" : Db.StockStatus(after, reorder);

            lblAvailable.Text = available.ToString();
            lblQuantity.Text = "− " + quantity;
            lblAfter.Text = after.ToString();
            lblUsed.Text = Db.Percent(quantity, available).ToString("0.0") + "%";
            lblValue.Text = "RM " + (quantity * unitCost).ToString("N2");
            lblStatus.Text = (item == null) ? "Select an item" : status;
            lblStatus.CssClass = after < 0 ? "badge badge-out" : Db.BadgeClass(lblStatus.Text);
        }

        // CREATE and UPDATE
        protected void btnSave_Click(object sender, EventArgs e)
        {
            Calculate();
            if (!Page.IsValid) return;

            SiteMaster master = (SiteMaster)Master;
            DataRow item = GetItem();
            int quantity = Convert.ToInt32(txtQuantity.Text);
            int available = (item == null) ? 0 : GetAvailable(item);
            if (quantity > available)
            {
                master.ShowMessage("Only " + available + " in stock. Please reduce the quantity.", false);
                return;
            }

            string sql;
            if (IssueId == 0)
            {
                txtNumber.Text = Db.NextNumber("STOCK_ISSUE", "IssueNo", "ISS", 4);
                sql = "INSERT INTO STOCK_ISSUE (IssueNo, ItemID, AdminID, Department, IssueDate, Quantity, RequestedBy, Purpose) " +
                      "VALUES (@number, @item, @admin, @department, @date, @quantity, @requestedBy, @purpose)";
            }
            else
            {
                sql = "UPDATE STOCK_ISSUE SET ItemID = @item, Department = @department, IssueDate = @date, Quantity = @quantity, " +
                      "RequestedBy = @requestedBy, Purpose = @purpose WHERE IssueID = @id";
            }

            try
            {
                using (SqlConnection con = new SqlConnection(Db.ConnectionString))
                using (SqlCommand cmd = new SqlCommand(sql, con))
                {
                    cmd.Parameters.AddWithValue("@id", IssueId);
                    cmd.Parameters.AddWithValue("@number", txtNumber.Text);
                    cmd.Parameters.AddWithValue("@item", Convert.ToInt32(ddlItem.SelectedValue));
                    cmd.Parameters.AddWithValue("@admin", (int)Session["AdminID"]);
                    cmd.Parameters.AddWithValue("@department", ddlDepartment.SelectedValue);
                    cmd.Parameters.AddWithValue("@date", Convert.ToDateTime(txtDate.Text));
                    cmd.Parameters.AddWithValue("@quantity", quantity);
                    cmd.Parameters.AddWithValue("@requestedBy", txtRequestedBy.Text.Trim());
                    cmd.Parameters.AddWithValue("@purpose", txtPurpose.Text.Trim());
                    con.Open();
                    cmd.ExecuteNonQuery();
                }
            }
            catch (SqlException)
            {
                master.ShowMessage("The issue could not be saved. Please try again.", false);
                return;
            }

            Session["Message"] = "Issue " + txtNumber.Text + " saved. Stock balance updated.";
            Response.Redirect("StockIssues.aspx");
        }
    }
}