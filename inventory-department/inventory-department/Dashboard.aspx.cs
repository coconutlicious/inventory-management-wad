using System;
using System.Data;
using System.Web.UI;

namespace inventory_department
{
    public partial class Dashboard : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            lblToday.Text = DateTime.Today.ToString("dddd, d MMMM yyyy");

            // Items with the least stock come first
            DataTable items = Db.GetTable("SELECT ItemName, UnitCost, ReorderLevel, Balance FROM vw_StockBalance " +
                "WHERE RecordStatus = 'Active' ORDER BY Balance * 1.0 / ReorderLevel, ItemName");
            decimal value = 0;
            int low = 0, outOfStock = 0;
            foreach (DataRow row in items.Rows)
            {
                value += Convert.ToInt32(row["Balance"]) * Convert.ToDecimal(row["UnitCost"]);
                string status = StatusText(row["Balance"], row["ReorderLevel"]);
                if (status == "Low") low++;
                if (status == "Out of stock") outOfStock++;
            }
            lblValue.Text = "RM " + value.ToString("N2");
            lblLow.Text = low.ToString();
            lblOut.Text = outOfStock.ToString();
            gvLevels.DataSource = items;
            gvLevels.DataBind();

            DataTable orders = Db.GetTable("SELECT OrderNo, ItemName, Accepted * 100.0 / Quantity AS ReceivedRate FROM vw_OrderStatus " +
                "WHERE Status IN ('Ordered', 'Part received') ORDER BY OrderNo");
            lblOrders.Text = orders.Rows.Count.ToString();
            rptOrders.DataSource = orders;
            rptOrders.DataBind();

            // The newest receipts and issues together
            rptMovements.DataSource = Db.GetTable(
                "SELECT TOP 4 m.ItemName, m.Detail, m.MoveDate, m.Change FROM (" +
                "SELECT i.ItemName, CONCAT('Issued to ', s.Department) AS Detail, s.IssueDate AS MoveDate, CONCAT('-', s.Quantity) AS Change, s.IssueNo AS RecordNo " +
                "FROM STOCK_ISSUE s JOIN STOCK_ITEM i ON i.ItemID = s.ItemID UNION ALL " +
                "SELECT i.ItemName, CONCAT('Received on ', o.OrderNo), r.ReceiptDate, CONCAT('+', r.QuantityReceived - r.QuantityDamaged), r.ReceiptNo " +
                "FROM STOCK_RECEIPT r JOIN PURCHASE_ORDER o ON o.OrderID = r.OrderID JOIN STOCK_ITEM i ON i.ItemID = o.ItemID) m " +
                "ORDER BY m.MoveDate DESC, m.RecordNo DESC");
            rptMovements.DataBind();
        }

        protected string StatusText(object balance, object reorderLevel)
        {
            return Db.StockStatus(Convert.ToInt32(balance), Convert.ToInt32(reorderLevel));
        }

        protected string GaugeClass(object balance, object reorderLevel)
        {
            return Convert.ToInt32(balance) <= Convert.ToInt32(reorderLevel) ? "low" : "";
        }

        // The bar is full at 2.5 times the reorder level, so the reorder mark sits at 40%
        protected int GaugeWidth(object balance, object reorderLevel)
        {
            int width = (int)Db.Percent(Convert.ToInt32(balance), Convert.ToInt32(reorderLevel) * 2.5m);
            return Math.Min(100, Math.Max(0, width));
        }
    }
}