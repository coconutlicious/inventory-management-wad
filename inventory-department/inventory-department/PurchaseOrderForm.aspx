<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="PurchaseOrderForm.aspx.cs" Inherits="inventory_department.OrderModule___tima.PurchaseOrderForm" %>

<%--- Page content. sebab akan dipanggil dalam Site.Master.---%>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <%--- Order form. Pressing Enter in this panel clicks the Save button. ---%>
    <h1>
        <asp:Literal ID="litTitle" runat="server" Text="New purchase order" /></h1>
    <p class="text-secondary">Module 4 by Tima</p>
    <%-- Lists all validation errors in one box when the form is not valid. --%>
    <asp:ValidationSummary ID="vsOrder" runat="server" HeaderText="Please fix the following:" CssClass="alert alert-danger" />

    <%-- Two columns on wide screens: the form on the left, the calculation on the right. --%>
    <div class="row g-4 align-items-start">
        <div class="col-xl-7">
            <div class="card p-4">
            <%-- Order form. Pressing Enter in this panel clicks the Save button. --%>
                 <asp:Panel ID="pnlForm" runat="server" CssClass="row g-3" DefaultButton="btnSave">
                    <%-- Order number: read only, the user cannot type here. --%>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtNumber" CssClass="form-label">Order number</asp:Label>
                        <asp:TextBox ID="txtNumber" runat="server" CssClass="form-control" ReadOnly="true" />
                    </div>

                    <%-- Supplier: dropdown list, required. --%>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="ddlSupplier" CssClass="form-label">Supplier</asp:Label>
                        <asp:DropDownList ID="ddlSupplier" runat="server" CssClass="form-select" />
                        <asp:RequiredFieldValidator ID="rfvSupplier" runat="server" ControlToValidate="ddlSupplier" ErrorMessage="Select a supplier." Text="Required" CssClass="error" Display="Dynamic" />
                    </div>

                    <%-- Supplier: dropdown list, required. --%>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="ddlItem" CssClass="form-label">Item</asp:Label>
                        <asp:DropDownList ID="ddlItem" runat="server" CssClass="form-select" />
                        <asp:RequiredFieldValidator ID="rfvItem" runat="server" ControlToValidate="ddlItem" ErrorMessage="Select an item." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:Label ID="lblLocked" runat="server" CssClass="hint" Visible="false">Item and status are locked because stock was received.</asp:Label>
                    </div>

                    <%-- Status: three fixed choices. --%>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="ddlStatus" CssClass="form-label">Status</asp:Label>
                        <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select">
                            <asp:ListItem>Draft</asp:ListItem>
                            <asp:ListItem>Ordered</asp:ListItem>
                            <asp:ListItem>Cancelled</asp:ListItem>
                        </asp:DropDownList>
                    </div>

                    <%-- Order date: required. The date rule is checked on the server by cvOrderDate_ServerValidate. --%>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtOrderDate" CssClass="form-label">Order date</asp:Label>
                        <asp:TextBox ID="txtOrderDate" runat="server" CssClass="form-control" TextMode="Date" />
                        <asp:RequiredFieldValidator ID="rfvOrderDate" runat="server" ControlToValidate="txtOrderDate" ErrorMessage="Order date is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:CustomValidator ID="cvOrderDate" runat="server" ControlToValidate="txtOrderDate" OnServerValidate="cvOrderDate_ServerValidate" ErrorMessage="Order date cannot be after today or after the first receipt." Text="Not after today or the first receipt" CssClass="error" Display="Dynamic" />
                    </div>

                    <%-- Expected delivery: required, and must be later than the order date. --%>
                    <div class="col-md-6">
                        <asp:Label runat="server" AssociatedControlID="txtExpected" CssClass="form-label">Expected delivery</asp:Label>
                        <asp:TextBox ID="txtExpected" runat="server" CssClass="form-control" TextMode="Date" />
                        <asp:RequiredFieldValidator ID="rfvExpected" runat="server" ControlToValidate="txtExpected" ErrorMessage="Expected delivery is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:CompareValidator ID="cmpExpected" runat="server" ControlToValidate="txtExpected" ControlToCompare="txtOrderDate" Operator="GreaterThan" Type="Date" ErrorMessage="Expected delivery must be after the order date." Text="Must be after the order date" CssClass="error" Display="Dynamic" />
                    </div>

                    <%-- Quantity: whole number from 1 to 100000. Changing it runs Recalculate. --%>
                    <div class="col-md-4">
                        <asp:Label runat="server" AssociatedControlID="txtQuantity" CssClass="form-label">Quantity</asp:Label>
                        <asp:TextBox ID="txtQuantity" runat="server" CssClass="form-control" TextMode="Number" AutoPostBack="true" OnTextChanged="Recalculate" />
                        <asp:RequiredFieldValidator ID="rfvQuantity" runat="server" ControlToValidate="txtQuantity" ErrorMessage="Quantity is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:RangeValidator ID="rvQuantity" runat="server" ControlToValidate="txtQuantity" Type="Integer" MinimumValue="1" MaximumValue="100000" ErrorMessage="Quantity must be a whole number from 1 to 100000." Text="Whole number, 1 to 100000" CssClass="error" Display="Dynamic" />
                    </div>

                    <%-- Unit price: from 0.01 to 99999. Changing it runs Recalculate. --%>
                    <div class="col-md-4">
                        <asp:Label runat="server" AssociatedControlID="txtPrice" CssClass="form-label">Unit price (RM)</asp:Label>
                        <asp:TextBox ID="txtPrice" runat="server" CssClass="form-control" TextMode="Number" step="0.01" AutoPostBack="true" OnTextChanged="Recalculate" />
                        <asp:RequiredFieldValidator ID="rfvPrice" runat="server" ControlToValidate="txtPrice" ErrorMessage="Unit price is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:RangeValidator ID="rvPrice" runat="server" ControlToValidate="txtPrice" Type="Double" MinimumValue="0.01" MaximumValue="99999" ErrorMessage="Unit price must be from 0.01 to 99999." Text="0.01 to 99999" CssClass="error" Display="Dynamic" />
                    </div>

                    <%-- Tax rate: from 0 to 20 percent. Changing it runs Recalculate. --%>
                    <div class="col-md-4">
                        <asp:Label runat="server" AssociatedControlID="txtTax" CssClass="form-label">Tax rate (%)</asp:Label>
                        <asp:TextBox ID="txtTax" runat="server" CssClass="form-control" TextMode="Number" step="0.01" AutoPostBack="true" OnTextChanged="Recalculate" />
                        <asp:RequiredFieldValidator ID="rfvTax" runat="server" ControlToValidate="txtTax" ErrorMessage="Tax rate is required." Text="Required" CssClass="error" Display="Dynamic" />
                        <asp:RangeValidator ID="rvTax" runat="server" ControlToValidate="txtTax" Type="Double" MinimumValue="0" MaximumValue="20" ErrorMessage="Tax rate must be from 0 to 20." Text="0 to 20" CssClass="error" Display="Dynamic" />
                    </div>
                </asp:Panel>

                <%-- Buttons: save the order, or go back to the order list. --%>
                <div class="mt-4">
                    <asp:Button ID="btnSave" runat="server" Text="Save order" CssClass="btn btn-stok me-2" OnClick="btnSave_Click" />
                    <a class="btn btn-plain" href="PurchaseOrders.aspx">Back to list</a>
                </div>
            </div>
        </div>

        <%-- Calculation. Only this panel refreshes when a number changes. --%>
        <div class="col-xl-5">
            <asp:UpdatePanel ID="upCalc" runat="server" UpdateMode="Conditional">
                <contenttemplate>
                    <div class="calc">
                        <h2>Order total</h2>
                        
                        <%-- Subtotal = quantity x unit price. --%>
                        <p>Subtotal − discount + tax</p>
                        <div class="line"><span>Subtotal<small>Quantity × unit price</small></span><asp:Label ID="lblSubtotal" runat="server" /></div>
                       
                       <%-- Discount: 3% from RM 2,000, 5% from RM 5,000. --%>
                        <div class="line"><span>Discount,
                            <asp:Label ID="lblDiscountRate" runat="server" />
                            <small>3% from RM 2,000, 5% from RM 5,000</small></span><asp:Label ID="lblDiscount" runat="server" /></div>
                        
                        <%-- Tax is calculated on the amount after discount. --%>
                        <div class="line"><span>Tax,
                            <asp:Label ID="lblTaxRate" runat="server" />
                            <small>On the discounted amount</small></span><asp:Label ID="lblTax" runat="server" /></div>
                       
                        <%-- Total = subtotal - discount + tax. --%>
                        <div class="line total"><span>Total</span><asp:Label ID="lblTotal" runat="server" /></div>
                        
                        <%-- Percentage of the ordered quantity that was received and accepted. --%>
                        <div class="line mb-0"><span>Received<small>Accepted ÷ ordered × 100</small></span><asp:Label ID="lblReceived" runat="server" /></div>
                    </div>
                </contenttemplate>
                <%-- These text boxes refresh this panel only, without reloading the full page. --%>
                <triggers>
                    <asp:AsyncPostBackTrigger ControlID="txtQuantity" EventName="TextChanged" />
                    <asp:AsyncPostBackTrigger ControlID="txtPrice" EventName="TextChanged" />
                    <asp:AsyncPostBackTrigger ControlID="txtTax" EventName="TextChanged" />
                </triggers>
            </asp:UpdatePanel>
        </div>
    </div>
</asp:Content>
