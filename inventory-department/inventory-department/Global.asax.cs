using System;
using System.Web;

namespace inventory_department
{
    public class Global : System.Web.HttpApplication
    {
        protected void Application_Start(object sender, EventArgs e)
        {
            // Makes the database and sample records on the first run
            DatabaseSetup.Run(Server.MapPath("~/App_Data/Database.sql"));
        }
    }
}