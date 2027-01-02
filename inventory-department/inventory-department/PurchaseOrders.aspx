<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="PurchaseOrders.aspx.cs" Inherits="inventory_department.OrderModule___tima.PurchaseOrders" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex flex-wrap justify-content-between align-items-end gap-2 mb-3">
        <div>
            <h1>Purchase Orders</h1>
            <span class="text-secondary">Module 4 by Tima</span>
        </div>
        <a class="btn btn-stok" href="PurchaseOrderForm.aspx">New order</a>
    </div>

    <%-- Search and filters --%>
    <asp:Panel ID="pnlFilter" runat="server" CssClass="row g-3 align-items-end mb-3" DefaultButton="btnApply">
        <div class="col-md-7">
            <asp:Label runat="server" AssociatedControlID="txtSearch" CssClass="form-label">Search</asp:Label>
            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" MaxLength="100" placeholder="Order, supplier or item" />
        </div>
        <div class="col-md-4">
            <asp:Label runat="server" AssociatedControlID="ddlStatus" CssClass="form-label">Status</asp:Label>
            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select">
                <asp:ListItem Value="" Text="All statuses" />
                <asp:ListItem>Draft</asp:ListItem>
                <asp:ListItem>Ordered</asp:ListItem>
                <asp:ListItem>Part received</asp:ListItem>
                <asp:ListItem>Completed</asp:ListItem>
                <asp:ListItem>Cancelled</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="col-md-1">
            <asp:Button ID="btnApply" runat="server" Text="Apply" CssClass="btn btn-plain w-100" OnClick="btnApply_Click" />
        </div>
    </asp:Panel>

    <%-- List of orders. Click a column heading to sort. --%>
    <div class="card table-responsive">
        <asp:GridView ID="gvOrders" runat="server" CssClass="table" GridLines="None" AutoGenerateColumns="False" DataKeyNames="OrderID"
            AllowSorting="True" OnSorting="gvOrders_Sorting" AllowPaging="True" PageSize="10" OnPageIndexChanging="gvOrders_PageIndexChanging"
            ShowFooter="True" EmptyDataText="No orders found." OnRowDeleting="gvOrders_RowDeleting">
            <footerstyle cssclass="foot" />
            <pagerstyle cssclass="pager" />
            <columns>
                <asp:BoundField DataField="OrderNo" HeaderText="Order" SortExpression="OrderNo" />
                <asp:BoundField DataField="ItemName" HeaderText="Item" SortExpression="ItemName" />
                <asp:BoundField DataField="SupplierName" HeaderText="Supplier" SortExpression="SupplierName" />
                <asp:BoundField DataField="OrderDate" HeaderText="Ordered on" SortExpression="OrderDate" DataFormatString="{0:d MMM yyyy}" />
                <asp:BoundField DataField="Quantity" HeaderText="Quantity" SortExpression="Quantity" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="Total" HeaderText="Total (RM)" SortExpression="Total" DataFormatString="{0:N2}" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" FooterStyle-CssClass="num" />
                <asp:BoundField DataField="ReceivedRate" HeaderText="Received" SortExpression="ReceivedRate" DataFormatString="{0:0.0}%" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" />
                <asp:TemplateField HeaderText="Status" SortExpression="Status">
                    <itemtemplate><span class='<%# inventory_department.Db.BadgeClass(Eval("Status").ToString()) %>'><%#: Eval("Status") %></span></itemtemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Actions">
                    <itemtemplate>
                        <a class="link-edit" href='PurchaseOrderForm.aspx?id=<%# Eval("OrderID") %>'><%# Eval("Status").ToString() == "Completed" ? "View" : "Edit" %></a>
                        <asp:LinkButton ID="btnDelete" runat="server" CommandName="Delete" CssClass="link-delete" CausesValidation="false"
                            Visible='<%# Eval("Status").ToString() == "Draft" %>'
                            OnClientClick="return confirm('Delete this draft order for good?');">
                            Delete</asp:LinkButton>
                    </itemtemplate>
                </asp:TemplateField>
            </columns>
        </asp:GridView>
    </div>
    <p class="hint mt-3">Only draft orders can be deleted. Received = accepted ÷ ordered × 100</p>
</asp:Content>
