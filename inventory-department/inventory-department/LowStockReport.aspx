<%@ Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="LowStockReport.aspx.cs" Inherits="inventory_department.LowStockReport" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex flex-wrap justify-content-between align-items-end gap-2 mb-3">
        <div>
            <h1>Low-Stock Report</h1>
            <asp:Label ID="lblSummary" runat="server" CssClass="text-secondary" />
        </div>
        <button type="button" class="btn btn-plain no-print" onclick="window.print();">Print report</button>
    </div>

    <asp:Panel ID="pnlFilter" runat="server" CssClass="row g-3 align-items-end mb-3 no-print" DefaultButton="btnApply">
        <div class="col-md-4">
            <asp:Label runat="server" AssociatedControlID="ddlCategory" CssClass="form-label">Category</asp:Label>
            <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-select">
                <asp:ListItem Value="" Text="All categories" />
                <asp:ListItem>Furniture</asp:ListItem>
                <asp:ListItem>Stationery</asp:ListItem>
                <asp:ListItem>Catering</asp:ListItem>
                <asp:ListItem>Equipment</asp:ListItem>
                <asp:ListItem>Sports</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="col-md-4">
            <asp:Label runat="server" AssociatedControlID="ddlSort" CssClass="form-label">Sort by</asp:Label>
            <asp:DropDownList ID="ddlSort" runat="server" CssClass="form-select">
                <asp:ListItem Value="Share ASC" Text="Most urgent first" />
                <asp:ListItem Value="EstimatedCost DESC" Text="Highest cost first" />
                <asp:ListItem Value="ItemName ASC" Text="Item name" />
            </asp:DropDownList>
        </div>
        <div class="col-md-2">
            <asp:Button ID="btnApply" runat="server" Text="Apply" CssClass="btn btn-plain w-100" OnClick="btnApply_Click" />
        </div>
    </asp:Panel>

    <div class="card table-responsive mb-4">
        <asp:GridView ID="gvReport" runat="server" CssClass="table" GridLines="None" AutoGenerateColumns="False" ShowFooter="True" EmptyDataText="No items need to be reordered.">
            <FooterStyle CssClass="foot" />
            <Columns>
                <asp:BoundField DataField="ItemName" HeaderText="Item" />
                <asp:TemplateField HeaderText="Status">
                    <ItemTemplate><span class='<%# inventory_department.Db.BadgeClass(Eval("StockStatus").ToString()) %>'><%#: Eval("StockStatus") %></span></ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="Balance" HeaderText="Balance" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="ReorderLevel" HeaderText="Reorder at" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="OnOrder" HeaderText="On order" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="Suggested" HeaderText="Suggested order" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="EstimatedCost" HeaderText="Est. cost (RM)" DataFormatString="{0:N2}" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" FooterStyle-CssClass="num" />
                <asp:TemplateField HeaderText="Action" HeaderStyle-CssClass="no-print" ItemStyle-CssClass="no-print" FooterStyle-CssClass="no-print">
                    <ItemTemplate>
                        <asp:HyperLink ID="lnkOrder" runat="server" CssClass="link-edit" Text="Create order" Visible='<%# Convert.ToInt32(Eval("Suggested")) > 0 %>'
                            NavigateUrl='<%# "~/OrderModule-tima/PurchaseOrderForm.aspx?item=" + Eval("ItemID") + "&quantity=" + Eval("Suggested") %>' />
                        <asp:Label ID="lblEnough" runat="server" CssClass="hint" Text="Enough on order" Visible='<%# Convert.ToInt32(Eval("Suggested")) == 0 %>' />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>

    <div class="card p-4">
        <h2>How the suggestion is worked out</h2>
        <p class="mb-1">(Reorder level × 2) − balance − quantity on order</p>
        <p class="hint mb-0">Example: a reorder level of 50, a balance of 0 and 80 on order gives (50 × 2) − 0 − 80 = 20. Draft orders are not counted as on order.</p>
    </div>
</asp:Content>