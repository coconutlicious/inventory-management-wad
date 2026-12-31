<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" MasterPageFile="~/Site.Master" Inherits="inventory_department.Dashboard" %>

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
                        <Columns>
                            <asp:BoundField DataField="ItemName" HeaderText="Item" />
                            <asp:TemplateField HeaderText="Level">
                                <ItemTemplate>
                                    <div class="gauge"><div class='<%# GaugeClass(Eval("Balance"), Eval("ReorderLevel")) %>' style='width: <%# GaugeWidth(Eval("Balance"), Eval("ReorderLevel")) %>%'></div></div>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="Balance" HeaderText="Balance" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" />
                            <asp:TemplateField HeaderText="Status">
                                <ItemTemplate><span class='<%# inventory_department.Db.BadgeClass(StatusText(Eval("Balance"), Eval("ReorderLevel"))) %>'><%# StatusText(Eval("Balance"), Eval("ReorderLevel")) %></span></ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
                <div class="p-3"><a class="link-edit" href="LowStockReport.aspx">See what to reorder</a></div>
            </div>
        </div>

        <div class="col-xl-5">
            <div class="card p-4 mb-4">
                <h2>Latest movements</h2>
                <asp:Repeater ID="rptMovements" runat="server">
                    <ItemTemplate>
                        <div class="d-flex justify-content-between mt-2">
                            <span><%#: Eval("ItemName") %><span class="hint d-block"><%#: Eval("Detail") %>, <%# Eval("MoveDate", "{0:d MMM yyyy}") %></span></span>
                            <strong><%#: Eval("Change") %></strong>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
            <div class="card p-4">
                <h2>Orders to receive</h2>
                <asp:Repeater ID="rptOrders" runat="server">
                    <ItemTemplate>
                        <div class="mt-2">
                            <div class="d-flex justify-content-between"><span><%#: Eval("OrderNo") %>, <%#: Eval("ItemName") %></span><strong><%# Eval("ReceivedRate", "{0:0}") %>%</strong></div>
                            <div class="progress" style="height: 8px"><div class="progress-bar" style='width: <%# Eval("ReceivedRate", "{0:0}") %>%'></div></div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </div>
</asp:Content>