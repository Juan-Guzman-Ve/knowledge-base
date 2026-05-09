
- remove from tasks definition to avoid using code snippets 
- see if we can simplify the instructions files into commands directly to have a compated installer that could go under .kb on each user profile folder (app data)
- azure devops mcp now needs to have a .pm to be ablw to work, the pem file will have gsk certificates from microsoft certificate storage
``` json 
"env": {
	"NODE_EXTRA_CA_CERTS": "C:\\Users\\jg066053\\gsk-ca-bundle.pem"
}
```
- each repo that implements the kb must have on his copilot instructions the mcp connections to help perform db research for that we will use an naming convention for the connections as USERNAME SERVERNAME
- para el mcp.json hay que buscar como se puede establecer por default que projecto tiene que usar directamente el agente cuando consume el mcp de azure