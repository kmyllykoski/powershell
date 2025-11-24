# Tämä skripti luo staattisen webbisivun Azureen
#
# Websivu luodaan Github repositoriosta GitHub Actionsin avulla ja 
# se päivittyy automaattisesti aina kun päähaaraan (main) tehdään muutos.

# Kirjautuminen Azureen
az login

# Resurssiryhmän luominen Azureen
az group create --name WebSite4AzureGroup --location westeurope

# Static webappin perustaminen Azureen
az staticwebapp create --name WebSiteTest --resource-group WebSite4AzureGroup --location westeurope `
 --source https://github.com/kmyllykoski/plasma `
 --branch main --login-with-github