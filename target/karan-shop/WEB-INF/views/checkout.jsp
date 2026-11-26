<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Checkout"/>
<%@ include file="header.jsp" %>
<section class="page-heading compact-heading"><p class="eyebrow">ALMOST YOURS</p><h1>Checkout</h1><p>Delivery, demo payment and order confirmation in one place.</p></section>
<nav class="checkout-steps" aria-label="Checkout progress">
    <span class="checkout-step-done">Cart</span>
    <span class="checkout-step-current" aria-current="step">Delivery &amp; payment</span>
    <span>Confirmation</span>
</nav>
<c:if test="${not empty param.error}"><div class="alert" role="alert"><c:out value="${param.error}"/></div></c:if>
<c:choose>
    <c:when test="${empty cartLines}"><div class="empty-state"><h2>Your cart is empty.</h2><a class="text-link" href="${pageContext.request.contextPath}/shop?action=products">Browse products →</a></div></c:when>
    <c:otherwise>
        <div class="cart-layout checkout-layout">
            <form class="form-stack checkout-form" action="${pageContext.request.contextPath}/shop" method="post">
                <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                <input type="hidden" name="action" value="place-order">
                <h2>Delivery details</h2>
                <p class="muted">We will use your account name and email for this order.</p>
                <label>Full shipping address<textarea name="address" rows="5" maxlength="1000" required><c:out value="${sessionScope.shopUser.address}"/></textarea></label>
                <fieldset class="payment-options">
                    <legend>Choose a demo payment method</legend>
                    <label class="payment-option"><input type="radio" name="paymentMethod" value="CARD" checked><span><strong>Demo card</strong><small>Simulated card payment</small></span></label>
                    <label class="payment-option"><input type="radio" name="paymentMethod" value="UPI"><span><strong>Demo UPI</strong><small>Simulated UPI payment</small></span></label>
                    <p class="payment-disclaimer">Demo checkout only. No card or UPI credentials are collected and no money is charged.</p>
                </fieldset>
                <button class="button button-dark" type="submit">Complete demo payment · ₹ <c:out value="${subtotal}"/></button>
                <a class="text-link" href="${pageContext.request.contextPath}/shop?action=cart">← Return to cart</a>
            </form>
            <aside class="summary-card">
                <p class="eyebrow">ORDER SUMMARY</p>
                <h2>Your items</h2>
                <c:forEach items="${cartLines}" var="line">
                    <div class="summary-product"><span><c:out value="${line.product.name}"/> × <c:out value="${line.quantity}"/></span><strong>₹ <c:out value="${line.lineTotal}"/></strong></div>
                </c:forEach>
                <div class="summary-row"><span>Delivery</span><strong>Included</strong></div>
                <div class="summary-row summary-total"><span>Total</span><strong>₹ <c:out value="${subtotal}"/></strong></div>
                <p class="payment-summary-note">Payment is simulated for this project. Order confirmation and payment reference are saved to your account.</p>
            </aside>
        </div>
    </c:otherwise>
</c:choose>
<%@ include file="footer.jsp" %>
