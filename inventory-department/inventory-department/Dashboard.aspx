<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="inventory_department.Dashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex flex-wrap justify-content-between align-items-end gap-2 mb-3">
        <div>
            <h1>Dashboard</h1>
            <asp:Label ID="lblToday" runat="server" CssClass="text-secondary" />
        </div>
        <div class="d-flex gap-2">
            <a class="btn btn-plain" href="ReceiptModule_Syimil/StockReceiptForm.aspx">Receive stock</a>
            <a class="btn btn-stok" href="IssueModule-aleeya/StockIssueForm.aspx">Issue stock</a>
        </div>
    </div>

    <div class="card p-4 mb-4">
        <div class="row g-3">
            <div class="col-md-4"><span class="text-secondary">Stock value</span><asp:Label ID="lblValue" runat="server" CssClass="big d-block" /></div>
            <div class="col-6 col-md"><span class="text-secondary">Low stock</span><asp:Label ID="lblLow" runat="server" CssClass="big d-block" /></div>
            <div class="col-6 col-md"><span class="text-secondary">Out of stock</span><asp:Label ID="lblOut" runat="server" CssClass="big d-block" /></div>
            <div class="col-6 col-md"><span class="text-secondary">Orders to receive</span><asp:Label ID="lblOrders" runat="server" CssClass="big d-block" /></div>
        </div>
    </div>

    <div class="row g-4">
        <div class="col-xl-7">
            <div class="card">
                <div class="d-flex flex-wrap justify-content-between align-items-baseline p-3 pb-2">
                    <h2 class="mb-0">Stock levels</h2>
                    <span class="hint">Dark mark = reorder level</span>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvLevels" runat="server" CssClass="table" GridLines="None" AutoGenerateColumns="False" EmptyDataText="No active items yet.">
                        <columns>
                            <asp:BoundField DataField="ItemName" HeaderText="Item" />
                            <asp:TemplateField HeaderText="Level">
                                <itemtemplate>
                                    <div class="gauge">
                                        <div class='<%# GaugeClass(Eval("Balance"), Eval("ReorderLevel")) %>' style='width: <%# GaugeWidth(Eval("Balance"), Eval("ReorderLevel")) %>%'></div>
                                    </div>
                                </itemtemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="Balance" HeaderText="Balance" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" />
                            <asp:TemplateField HeaderText="Status">
                                <itemtemplate><span class='<%# inventory_department.Db.BadgeClass(StatusText(Eval("Balance"), Eval("ReorderLevel"))) %>'><%# StatusText(Eval("Balance"), Eval("ReorderLevel")) %></span></itemtemplate>
                            </asp:TemplateField>
                        </columns>
                    </asp:GridView>
                </div>
                <div class="p-3"><a class="link-edit" href="LowStockReport.aspx">See what to reorder</a></div>
            </div>
        </div>

        <div class="col-xl-5">
            <div class="card p-4 mb-4">
                <h2>Latest movements</h2>
                <asp:Repeater ID="rptMovements" runat="server">
                    <itemtemplate>
                        <div class="d-flex justify-content-between mt-2">
                            <span><%#: Eval("ItemName") %><span class="hint d-block"><%#: Eval("Detail") %>, <%# Eval("MoveDate", "{0:d MMM yyyy}") %></span></span>
                            <strong><%#: Eval("Change") %></strong>
                        </div>
                    </itemtemplate>
                </asp:Repeater>
            </div>
            <div class="card p-4">
                <h2>Orders to receive</h2>
                <asp:Repeater ID="rptOrders" runat="server">
                    <itemtemplate>
                        <div class="mt-2">
                            <div class="d-flex justify-content-between"><span><%#: Eval("OrderNo") %>, <%#: Eval("ItemName") %></span><strong><%# Eval("ReceivedRate", "{0:0}") %>%</strong></div>
                            <div class="progress" style="height: 8px">
                                <div class="progress-bar" style='width: <%# Eval("ReceivedRate", "{0:0}") %>%'></div>
                            </div>
                        </div>
                    </itemtemplate>
                </asp:Repeater>
            </div>
        </div>
    </div>
</asp:Content>
2. Dashboard.aspx.cs
csharp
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
3. Dashboard.aspx.designer.cs
csharp
namespace inventory_department
{
    public partial class Dashboard
    {
        protected global::System.Web.UI.WebControls.Label lblToday;
        protected global::System.Web.UI.WebControls.Label lblValue;
        protected global::System.Web.UI.WebControls.Label lblLow;
        protected global::System.Web.UI.WebControls.Label lblOut;
        protected global::System.Web.UI.WebControls.Label lblOrders;
        protected global::System.Web.UI.WebControls.GridView gvLevels;
        protected global::System.Web.UI.WebControls.Repeater rptMovements;
        protected global::System.Web.UI.WebControls.Repeater rptOrders;
    }
}