<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Your profile"/>
<%@ include file="header.jsp" %>
<section class="page-heading compact-heading"><p class="eyebrow">ACCOUNT SETTINGS</p><h1>Your profile</h1></section>
<c:if test="${not empty param.notice}"><div class="notice"><c:out value="${param.notice}"/></div></c:if>
<c:if test="${not empty errorMessage}"><div class="alert" role="alert"><c:out value="${errorMessage}"/></div></c:if>
<section class="profile-overview">
    <span class="profile-avatar" aria-hidden="true"><c:out value="${fn:substring(user.name, 0, 1)}"/></span>
    <div><p class="eyebrow">YOUR ACCOUNT</p><h2><c:out value="${user.name}"/></h2><p><c:out value="${user.email}"/></p></div>
    <a class="button button-outline" href="${pageContext.request.contextPath}/shop?action=orders">View my orders</a>
</section>
<div class="profile-layout">
    <section class="panel">
        <h2>Personal information</h2>
        <form class="form-stack" action="${pageContext.request.contextPath}/shop" method="post">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="action" value="update-profile">
            <label>Full name<input type="text" name="name" value="<c:out value='${user.name}'/>" maxlength="100" required></label>
            <label>Email address<input type="email" value="<c:out value='${user.email}'/>" disabled></label>
            <label>Phone number<input type="tel" name="phone" value="<c:out value='${user.phone}'/>" maxlength="30"></label>
            <label>Delivery address<textarea name="address" rows="4" maxlength="1000"><c:out value="${user.address}"/></textarea></label>
            <button class="button button-dark" type="submit">Save profile</button>
        </form>
    </section>
    <section class="panel">
        <h2>Change password</h2>
        <form class="form-stack" action="${pageContext.request.contextPath}/shop" method="post">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="action" value="change-password">
            <label>Current password<input type="password" name="currentPassword" autocomplete="current-password" maxlength="72" required></label>
            <label>New password<input type="password" name="newPassword" autocomplete="new-password" minlength="8" maxlength="72" required></label>
            <button class="button button-outline" type="submit">Update password</button>
        </form>
    </section>
</div>
<%@ include file="footer.jsp" %>
