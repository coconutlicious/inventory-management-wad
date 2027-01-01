<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="StockIssues.aspx.cs" Inherits="inventory_department.IssueModule_aleeya.StockIssues" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex flex-wrap justify-content-between align-items-end gap-2 mb-3">
        <div>
            <h1>Stock Issues</h1>
            <span class="text-secondary">Module 3 by [MEMBER NAME]</span>
        </div>
        <a class="btn btn-stok" href="StockIssueForm.aspx">Issue stock</a>
    </div>

    <%-- Search and filters --%>
    <asp:Panel ID="pnlFilter" runat="server" CssClass="row g-3 align-items-end mb-3" DefaultButton="btnApply">
        <div class="col-md-4">
            <asp:Label runat="server" AssociatedControlID="txtSearch" CssClass="form-label">Search</asp:Label>
            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" MaxLength="100" placeholder="Issue number or item" />
        </div>
        <div class="col-md-3">
            <asp:Label runat="server" AssociatedControlID="ddlDepartment" CssClass="form-label">Department</asp:Label>
            <asp:DropDownList ID="ddlDepartment" runat="server" CssClass="form-select" />
        </div>
        <div class="col-md-2">
            <asp:Label runat="server" AssociatedControlID="txtFrom" CssClass="form-label">Issued from</asp:Label>
            <asp:TextBox ID="txtFrom" runat="server" CssClass="form-control" TextMode="Date" />
        </div>
        <div class="col-md-2">
            <asp:Label runat="server" AssociatedControlID="txtTo" CssClass="form-label">Issued to</asp:Label>
            <asp:TextBox ID="txtTo" runat="server" CssClass="form-control" TextMode="Date" />
        </div>
        <div class="col-md-1">
            <asp:Button ID="btnApply" runat="server" Text="Apply" CssClass="btn btn-plain w-100" OnClick="btnApply_Click" />
        </div>
        <div class="col-12 mt-0">
            <asp:CompareValidator ID="cvDates" runat="server" ControlToValidate="txtTo" ControlToCompare="txtFrom" Operator="GreaterThanEqual" Type="Date" ErrorMessage="The second date cannot be before the first date." CssClass="error" Display="Dynamic" />
        </div>
    </asp:Panel>

    <%-- List of issues. Click a column heading to sort. --%>
    <div class="card table-responsive">
        <asp:GridView ID="gvIssues" runat="server" CssClass="table" GridLines="None" AutoGenerateColumns="False" DataKeyNames="IssueID"
            AllowSorting="True" OnSorting="gvIssues_Sorting" AllowPaging="True" PageSize="10" OnPageIndexChanging="gvIssues_PageIndexChanging"
            ShowFooter="True" EmptyDataText="No stock issues found." OnRowDeleting="gvIssues_RowDeleting">
            <FooterStyle CssClass="foot" />
            <PagerStyle CssClass="pager" />
            <Columns>
                <asp:BoundField DataField="IssueNo" HeaderText="Issue" SortExpression="IssueNo" />
                <asp:BoundField DataField="ItemName" HeaderText="Item" SortExpression="ItemName" />
                <asp:BoundField DataField="Department" HeaderText="Department" SortExpression="Department" />
                <asp:BoundField DataField="IssueDate" HeaderText="Date" SortExpression="IssueDate" DataFormatString="{0:d MMM yyyy}" />
                <asp:BoundField DataField="Quantity" HeaderText="Quantity" SortExpression="Quantity" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" FooterStyle-CssClass="num" />
                <asp:BoundField DataField="StockUsed" HeaderText="Stock used" SortExpression="StockUsed" DataFormatString="{0:0.0}%" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="IssueValue" HeaderText="Value (RM)" SortExpression="IssueValue" DataFormatString="{0:N2}" HeaderStyle-CssClass="num" ItemStyle-CssClass="num" FooterStyle-CssClass="num" />
                <asp:TemplateField HeaderText="Actions">
                    <ItemTemplate>
                        <a class="link-edit" href='StockIssueForm.aspx?id=<%# Eval("IssueID") %>'>Edit</a>
                        <asp:LinkButton ID="btnDelete" runat="server" CommandName="Delete" CssClass="link-delete" CausesValidation="false"
                            OnClientClick="return confirm('Delete this issue? The quantity will go back into stock.');">Delete</asp:LinkButton>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
    <p class="hint mt-3">Stock used = quantity issued ÷ balance before the issue × 100</p>
</asp:Content>

