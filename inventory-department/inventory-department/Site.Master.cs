using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.HtmlControls;

namespace inventory_department
{
    public partial class SiteMaster : MasterPage
    {
        // Runs before every page that uses this master, so all of them are protected
        protected void Page_Init(object sender, EventArgs e)
        {
            // After logout, the browser's Back button must not show old pages
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();

            if (Session["AdminID"] == null)
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            // Ties each form to this login, so other websites cannot submit it
            Page.ViewStateUserKey = Session.SessionID;
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            lblUser.Text = Server.HtmlEncode(Session["FullName"].ToString());

            SetLink(lnkDashboard, "~/Dashboard.aspx");
            SetLink(lnkItems, "~/ItemModule-alysa/");
            SetLink(lnkReceipts, "~/ReceiptModule_Syimil/");
            SetLink(lnkIssues, "~/IssueModule-aleeya/");
            SetLink(lnkOrders, "~/OrderModule-tima/");
            SetLink(lnkReport, "~/LowStockReport.aspx");

            // A form saves its message in Session, then the list page shows it once
            if (Session["Message"] != null)
            {
                ShowMessage(Session["Message"].ToString(), true);
                Session.Remove("Message");
            }
        }

        private void SetLink(HtmlAnchor link, string path)
        {
            bool current = Request.AppRelativeCurrentExecutionFilePath.StartsWith(path, StringComparison.OrdinalIgnoreCase);
            link.Attributes["class"] = current ? "nav-link active" : "nav-link";
        }

        // Green box for success, red box for a problem
        public void ShowMessage(string text, bool success)
        {
            lblMessage.Text = Server.HtmlEncode(text);
            lblMessage.CssClass = success ? "alert alert-success d-block" : "alert alert-danger d-block";
            lblMessage.Visible = true;
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/Login.aspx");
        }
    }
}