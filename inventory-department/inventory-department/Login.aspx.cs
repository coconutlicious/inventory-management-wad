using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace inventory_department
{
    public partial class Login : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Already logged in: go straight to the dashboard
            if (Session["AdminID"] != null) Response.Redirect("~/Dashboard.aspx");
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            DataTable dt = Db.GetTable("SELECT AdminID, FullName, PasswordHash FROM ADMINISTRATOR WHERE Username = @username",
                new SqlParameter("@username", txtUsername.Text.Trim()));

            // The same message for both mistakes, so nobody can guess which usernames exist
            if (dt.Rows.Count == 0 || !PasswordHelper.Verify(txtPassword.Text, dt.Rows[0]["PasswordHash"].ToString()))
            {
                lblError.Text = "Username or password is incorrect.";
                lblError.Visible = true;
                return;
            }

            // These Session values are what every other page checks
            Session["AdminID"] = (int)dt.Rows[0]["AdminID"];
            Session["FullName"] = dt.Rows[0]["FullName"].ToString();
            Response.Redirect("~/Dashboard.aspx");
        }
    }
}