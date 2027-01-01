<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="StockIssueForm.aspx.cs" Inherits="inventory_department.IssueModule_aleeya.StockIssueForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <h1><asp:Literal ID="litTitle" runat="server" Text="Issue stock" /></h1>
    <p class="text-secondary">Module 3 by [MEMBER NAME]</p>
    <asp:ValidationSummary ID="vsIssue" runat="server" HeaderText="Please fix the following:" CssClass="alert alert-danger" />

    <div class="row g-4 align-items-start">
        <div class="col-xl-7">
            <asp:Panel ID="pnlForm" runat="server" CssClass="card p-4" DefaultButton="btnSave">
                <div class="row g-3">
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtNumber" CssClass="form-label">Issue number</asp:Label>
                        <asp:TextBox ID="txtNumber" runat="server" CssClass="form-control" ReadOnly="true" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="ddlItem" CssClass="form-label">Item</asp:Label>
                        <asp:DropDownList ID="ddlItem" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="Recalculate" />
                        <asp:RequiredFieldValidator ID="rfvItem" runat="server" ControlToValidate="ddlItem" ErrorMessage="Select an item." Text="Required" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="ddlDepartment" CssClass="form-label">Department</asp:Label>
                        <asp:DropDownList ID="ddlDepartment" runat="server" CssClass="form-select" />
                        <asp:RequiredFieldValidator ID="rfvDepartment" runat="server" ControlToValidate="ddlDepartment" ErrorMessage="Select a department." Text="Required" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtDate" CssClass="form-label">Issue date</asp:Label>
                        <asp:TextBox ID="txtDate" runat="server" CssClass="form-control" TextMode="Date" />
                        <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="txtDate" ErrorMessage="Issue date is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:RangeValidator ID="rvDate" runat="server" ControlToValidate="txtDate" Type="Date" ErrorMessage="Issue date must be from 1 January 2026 up to today." Text="From 1 January 2026 up to today" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtQuantity" CssClass="form-label">Quantity</asp:Label>
                        <asp:TextBox ID="txtQuantity" runat="server" CssClass="form-control" TextMode="Number" AutoPostBack="true" OnTextChanged="Recalculate" />
                        <asp:RequiredFieldValidator ID="rfvQuantity" runat="server" ControlToValidate="txtQuantity" ErrorMessage="Quantity is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:RangeValidator ID="rvQuantity" runat="server" ControlToValidate="txtQuantity" Type="Integer" MinimumValue="1" MaximumValue="100000" ErrorMessage="Quantity must be a whole number, 1 or more." Text="Whole number, 1 or more" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtRequestedBy" CssClass="form-label">Requested by</asp:Label>
                        <asp:TextBox ID="txtRequestedBy" runat="server" CssClass="form-control" MaxLength="100" />
                        <asp:RequiredFieldValidator ID="rfvRequestedBy" runat="server" ControlToValidate="txtRequestedBy" ErrorMessage="Requested by is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:RegularExpressionValidator ID="revRequestedBy" runat="server" ControlToValidate="txtRequestedBy" ValidationExpression="^[A-Za-z][A-Za-z .'@/\-]{2,99}$" ErrorMessage="Requested by must be a name with at least 3 letters." Text="Enter a name, at least 3 letters" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-12">
                        <asp:Label runat="server" AssociatedControlID="txtPurpose" CssClass="form-label">Purpose</asp:Label>
                        <asp:TextBox ID="txtPurpose" runat="server" CssClass="form-control" MaxLength="255" />
                        <asp:RequiredFieldValidator ID="rfvPurpose" runat="server" ControlToValidate="txtPurpose" ErrorMessage="Purpose is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:RegularExpressionValidator ID="revPurpose" runat="server" ControlToValidate="txtPurpose" ValidationExpression="^.{5,255}$" ErrorMessage="Purpose needs at least 5 characters." Text="At least 5 characters" CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="col-12">
                        <asp:Button ID="btnSave" runat="server" Text="Save issue" CssClass="btn btn-stok" OnClick="btnSave_Click" />
                        <a class="btn btn-plain ms-2" href="StockIssues.aspx">Back to list</a>
                    </div>
                </div>
            </asp:Panel>
        </div>

        <%-- Calculation. Only this panel refreshes when a number changes. --%>
        <div class="col-xl-5">
            <asp:UpdatePanel ID="upCalc" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    <div class="calc">
                        <h2>Effect on stock</h2>
                        <p>Balance after = in stock − quantity</p>
                        <div class="line"><span>In stock</span><asp:Label ID="lblAvailable" runat="server" /></div>
                        <div class="line"><span>Quantity to issue</span><asp:Label ID="lblQuantity" runat="server" /></div>
                        <div class="line total"><span>Balance after</span><asp:Label ID="lblAfter" runat="server" /></div>
                        <div class="line"><span>Stock used<small>Quantity ÷ in stock × 100</small></span><asp:Label ID="lblUsed" runat="server" /></div>
                        <div class="line"><span>Issue value<small>Quantity × unit cost</small></span><asp:Label ID="lblValue" runat="server" /></div>
                        <div class="line mb-0"><span>Status after<small>Compared with the reorder level</small></span><asp:Label ID="lblStatus" runat="server" /></div>
                    </div>
                </ContentTemplate>
                <Triggers>
                    <asp:AsyncPostBackTrigger ControlID="ddlItem" EventName="SelectedIndexChanged" />
                    <asp:AsyncPostBackTrigger ControlID="txtQuantity" EventName="TextChanged" />
                </Triggers>
            </asp:UpdatePanel>
        </div>
    </div>
</asp:Content>
