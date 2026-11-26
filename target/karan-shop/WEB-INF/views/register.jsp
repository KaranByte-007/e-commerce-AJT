<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Create account"/>
<c:set var="bodyClass" value="auth-page"/>
<%@ include file="header.jsp" %>
<section class="auth-wrap">
    <p class="eyebrow">JOIN KARAN SHOP</p>
    <h1>Create your account</h1>
    <c:if test="${not empty errorMessage}"><div class="alert" role="alert"><c:out value="${errorMessage}"/></div></c:if>
    <form class="form-stack" action="${pageContext.request.contextPath}/shop" method="post">
        <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
        <input type="hidden" name="action" value="register">
        <label>Full name<input type="text" name="name" autocomplete="name" maxlength="100" required></label>
        <label>Email address<input type="email" name="email" autocomplete="email" maxlength="190" required></label>
        <label>Phone number <span class="muted">(optional)</span><input type="tel" name="phone" autocomplete="tel" maxlength="30"></label>
        <label>Password <span class="muted">(at least 8 characters; max 72 UTF-8 bytes)</span><input type="password" name="password" autocomplete="new-password" minlength="8" maxlength="72" required></label>
        <button class="button button-dark button-full" type="submit">Create account</button>
    </form>
    <p class="form-note">Already have an account? <a href="${pageContext.request.contextPath}/shop?action=login">Sign in</a></p>
</section>
<%@ include file="footer.jsp" %>
