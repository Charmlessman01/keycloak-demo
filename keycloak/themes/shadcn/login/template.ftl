<#macro registrationLayout bodyClass="" displayInfo=false displayMessage=true displayRequiredFields=false>
<!DOCTYPE html>
<html lang="${properties.kcHtmlClass!}" dir="<#if realm?? && realm.rtl?? && realm.rtl>rtl<#else>ltr</#if>">
<head>
    <meta charset="utf-8">
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
    <meta name="robots" content="noindex, nofollow">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <#if properties.meta?has_content>
        <#list properties.meta?split(' ') as meta>
            <meta name="${meta?split('==')[0]}" content="${meta?split('==')[1]}"/>
        </#list>
    </#if>
    <title>${msg("loginTitle",(realm.displayName!''))}</title>
    <link rel="icon" href="${url.resourcesPath}/img/favicon.ico" />
    
    <#-- Inject Tailwind CSS and Shadcn Variables -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {
            darkMode: ["class"],
            theme: {
                extend: {
                    colors: {
                        border: "hsl(var(--border))",
                        input: "hsl(var(--input))",
                        ring: "hsl(var(--ring))",
                        background: "hsl(var(--background))",
                        foreground: "hsl(var(--foreground))",
                        primary: {
                            DEFAULT: "hsl(var(--primary))",
                            foreground: "hsl(var(--primary-foreground))",
                        },
                        secondary: {
                            DEFAULT: "hsl(var(--secondary))",
                            foreground: "hsl(var(--secondary-foreground))",
                        },
                        destructive: {
                            DEFAULT: "hsl(var(--destructive))",
                            foreground: "hsl(var(--destructive-foreground))",
                        },
                        muted: {
                            DEFAULT: "hsl(var(--muted))",
                            foreground: "hsl(var(--muted-foreground))",
                        },
                        card: {
                            DEFAULT: "hsl(var(--card))",
                            foreground: "hsl(var(--card-foreground))",
                        },
                    },
                    borderRadius: {
                        lg: "var(--radius)",
                        md: "calc(var(--radius) - 2px)",
                        sm: "calc(var(--radius) - 4px)",
                    },
                }
            }
        }
    </script>
    <style>
        :root {
            --background: 0 0% 100%;
            --foreground: 240 10% 3.9%;
            --card: 0 0% 100%;
            --card-foreground: 240 10% 3.9%;
            --popover: 0 0% 100%;
            --popover-foreground: 240 10% 3.9%;
            --primary: 240 5.9% 10%;
            --primary-foreground: 0 0% 98%;
            --secondary: 240 4.8% 95.9%;
            --secondary-foreground: 240 5.9% 10%;
            --muted: 240 4.8% 95.9%;
            --muted-foreground: 240 3.8% 46.1%;
            --accent: 240 4.8% 95.9%;
            --accent-foreground: 240 5.9% 10%;
            --destructive: 0 84.2% 60.2%;
            --destructive-foreground: 0 0% 98%;
            --border: 240 5.9% 90%;
            --input: 240 5.9% 90%;
            --ring: 240 10% 3.9%;
            --radius: 0.5rem;
        }

        .dark {
            --background: 240 10% 3.9%;
            --foreground: 0 0% 98%;
            --card: 240 10% 3.9%;
            --card-foreground: 0 0% 98%;
            --popover: 240 10% 3.9%;
            --popover-foreground: 0 0% 98%;
            --primary: 0 0% 98%;
            --primary-foreground: 240 5.9% 10%;
            --secondary: 240 3.7% 15.9%;
            --secondary-foreground: 0 0% 98%;
            --muted: 240 3.7% 15.9%;
            --muted-foreground: 240 5% 64.9%;
            --accent: 240 3.7% 15.9%;
            --accent-foreground: 0 0% 98%;
            --destructive: 0 62.8% 30.6%;
            --destructive-foreground: 0 0% 98%;
            --border: 240 3.7% 15.9%;
            --input: 240 3.7% 15.9%;
            --ring: 240 4.9% 83.9%;
        }

        body {
            font-family: ui-sans-serif, system-ui, sans-serif, "Apple Color Emoji", "Segoe UI Emoji", "Segoe UI Symbol", "Noto Color Emoji";
        }
    </style>
</head>

<body class="min-h-screen bg-muted/30 flex items-center justify-center p-4 antialiased">
    <div class="w-full max-w-sm">
        
        <#-- Theme Toggle & Header area -->
        <div class="flex flex-col items-center space-y-2 mb-8">
            <h1 class="text-2xl font-semibold tracking-tight text-foreground">
                <#if realm?? && realm.displayNameHtml?? && realm.displayNameHtml?has_content>
                    ${realm.displayNameHtml?no_esc}
                <#elseif realm?? && realm.displayName??>
                    ${realm.displayName}
                <#else>
                    Login
                </#if>
            </h1>
            <p class="text-sm text-muted-foreground">
                <#nested "header">
            </p>
        </div>

        <#-- Main Card -->
        <div class="rounded-xl border bg-card text-card-foreground shadow-sm">
            <#-- Alerts / Messages -->
            <#if displayMessage && message?has_content && (message.type != 'warning' || !isAppInitiatedAction??)>
                <div class="p-4 border-b">
                    <#if message.type = 'success'>
                        <div class="p-3 bg-green-50/50 text-green-600 rounded-md border border-green-200 text-sm">
                            ${kcSanitize(message.summary)?no_esc}
                        </div>
                    <#elseif message.type = 'warning'>
                        <div class="p-3 bg-yellow-50/50 text-yellow-700 rounded-md border border-yellow-200 text-sm">
                            ${kcSanitize(message.summary)?no_esc}
                        </div>
                    <#elseif message.type = 'error'>
                        <div class="p-3 bg-destructive/10 text-destructive rounded-md border border-destructive/20 text-sm">
                            ${kcSanitize(message.summary)?no_esc}
                        </div>
                    <#elseif message.type = 'info'>
                        <div class="p-3 bg-blue-50/50 text-blue-700 rounded-md border border-blue-200 text-sm">
                            ${kcSanitize(message.summary)?no_esc}
                        </div>
                    </#if>
                </div>
            </#if>

            <#-- Form Content -->
            <div class="p-6 pt-6">
                <#nested "form">
            </div>

            <#-- Footer / Links -->
            <#if displayInfo>
                <div class="p-6 pt-0 flex items-center justify-center text-sm border-t mt-2 pt-4 bg-muted/10 rounded-b-xl">
                    <#nested "info">
                </div>
            </#if>
        </div>
        
    </div>
</body>
</html>
</#macro>
