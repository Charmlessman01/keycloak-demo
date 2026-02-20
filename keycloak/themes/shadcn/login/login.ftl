<#import "template.ftl" as layout>
<@layout.registrationLayout displayMessage=!messagesPerField.existsError('username','password') displayInfo=(realm?? && realm.password?? && realm.password) && (realm.registrationAllowed?? && realm.registrationAllowed) && !registrationDisabled??; section>
    <#if section = "header">
        ${msg("loginAccountTitle")}
    <#elseif section = "form">
        <div class="w-full">
            <#if realm.password>
                <form id="kc-form-login" onsubmit="login.disabled = true; return true;" action="${url.loginAction}" method="post" class="space-y-4">
                    <#if !usernameHidden??>
                        <div class="space-y-2">
                            <label for="username" class="text-sm font-medium leading-none peer-disabled:cursor-not-allowed peer-disabled:opacity-70">
                                <#if !realm.loginWithEmailAllowed>${msg("username")}<#elseif !realm.registrationEmailAsUsername>${msg("usernameOrEmail")}<#else>${msg("email")}</#if>
                            </label>

                            <input tabindex="1" id="username" class="flex h-10 w-full rounded-md border border-input bg-background px-3 py-2 text-sm ring-offset-background file:border-0 file:bg-transparent file:text-sm file:font-medium placeholder:text-muted-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-50" name="username" value="${(login.username!'')}"  type="text" autofocus autocomplete="off"
                                aria-invalid="<#if messagesPerField.existsError('username','password')>true</#if>"
                            />

                            <#if messagesPerField.existsError('username','password')>
                                <p class="text-[0.8rem] font-medium text-destructive" id="input-error">
                                    ${kcSanitize(messagesPerField.getFirstError('username','password'))?no_esc}
                                </p>
                            </#if>
                        </div>
                    </#if>

                    <div class="space-y-2">
                        <div class="flex items-center justify-between">
                            <label for="password" class="text-sm font-medium leading-none peer-disabled:cursor-not-allowed peer-disabled:opacity-70">${msg("password")}</label>
                            <#if realm.resetPasswordAllowed>
                                <a tabindex="5" href="${url.loginResetCredentialsUrl}" class="text-sm text-primary hover:underline underline-offset-4">${msg("doForgotPassword")}</a>
                            </#if>
                        </div>

                        <input tabindex="2" id="password" class="flex h-10 w-full rounded-md border border-input bg-background px-3 py-2 text-sm ring-offset-background file:border-0 file:bg-transparent file:text-sm file:font-medium placeholder:text-muted-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-50" name="password" type="password" autocomplete="off"
                            aria-invalid="<#if messagesPerField.existsError('username','password')>true</#if>"
                        />
                        
                        <#if usernameHidden?? && messagesPerField.existsError('username','password')>
                            <p class="text-[0.8rem] font-medium text-destructive" id="input-error">
                                ${kcSanitize(messagesPerField.getFirstError('username','password'))?no_esc}
                            </p>
                        </#if>
                    </div>

                    <div class="flex items-center space-x-2 pt-2">
                        <div class="flex items-center space-x-2">
                            <#if realm.rememberMe && !usernameHidden??>
                                <input tabindex="3" id="rememberMe" name="rememberMe" type="checkbox" class="peer h-4 w-4 shrink-0 rounded-sm border border-primary ring-offset-background focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-50 data-[state=checked]:bg-primary data-[state=checked]:text-primary-foreground" <#if login.rememberMe??>checked</#if>>
                                <label for="rememberMe" class="text-sm font-medium leading-none peer-disabled:cursor-not-allowed peer-disabled:opacity-70">${msg("rememberMe")}</label>
                            </#if>
                        </div>
                    </div>

                    <div id="kc-form-buttons" class="pt-4">
                        <input type="hidden" id="id-hidden-input" name="credentialId" <#if auth.selectedCredential?has_content>value="${auth.selectedCredential}"</#if>/>
                        <button tabindex="4" class="inline-flex w-full items-center justify-center whitespace-nowrap rounded-md text-sm font-medium ring-offset-background transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 disabled:pointer-events-none disabled:opacity-50 bg-primary text-primary-foreground hover:bg-primary/90 h-10 px-4 py-2" name="login" id="kc-login" type="submit">${msg("doLogIn")}</button>
                    </div>
                </form>
            </#if>
        </div>

        <#if (realm?? && realm.password?? && realm.password) && (social?? && social.providers??)>
            <div id="kc-social-providers" class="mt-6 flex flex-col items-center">
                <div class="relative flex py-5 items-center w-full">
                    <div class="flex-grow border-t border-border"></div>
                    <span class="flex-shrink-0 mx-4 text-muted-foreground text-sm uppercase">Or continue with</span>
                    <div class="flex-grow border-t border-border"></div>
                </div>

                <div class="grid w-full grid-cols-1 gap-2">
                    <#list social.providers as p>
                        <a id="social-${p.alias}" class="inline-flex w-full items-center justify-center whitespace-nowrap rounded-md text-sm font-medium ring-offset-background transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 disabled:pointer-events-none disabled:opacity-50 border border-input bg-background hover:bg-accent hover:text-accent-foreground h-10 px-4 py-2" type="button" href="${p.loginUrl}">
                            <#if p.iconClasses?? && p.iconClasses?has_content>
                                <i class="${properties.kcCommonLogoIdP!} ${p.iconClasses!} mr-2 bg-cover bg-center" aria-hidden="true"></i>
                            <#else>
                                <span class="${properties.kcFormSocialAccountNameClass!}">${p.displayName!}</span>
                            </#if>
                        </a>
                    </#list>
                </div>
            </div>
        </#if>
    <#elseif section = "info" >
        <#if (realm?? && realm.password?? && realm.password) && (realm.registrationAllowed?? && realm.registrationAllowed) && !registrationDisabled??>
            <div id="kc-registration" class="text-sm text-muted-foreground w-full text-center">
                <span>${msg("noAccount")} <a tabindex="6" href="${url.registrationUrl}" class="font-semibold text-primary hover:underline">${msg("doRegister")}</a></span>
            </div>
        </#if>
    </#if>
</@layout.registrationLayout>
