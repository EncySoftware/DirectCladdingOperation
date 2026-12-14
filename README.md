# Direct cladding operation for the ENCY CAM
This repository presents an example implementation of an operation for ENCY that calculates a toolpath for additive machining by directly transforming input geometric curves into tool movements at given speeds and with specified linking strategy parameters.

Here are presented both the source codes for studying the methods of programmatically generating a toolpath in the CAM system, and the extension itself, published in the ENCY Extension Store.

<img width="1918" height="1038" alt="ency_Ov5l1jIsUg" src="https://github.com/user-attachments/assets/e19861a7-4199-4253-a864-410de37f492d" />

## Installation
1. Download and install ENCY 3 (https://encycam.com/download).

2. In ENCY, open **Start page → Extensions**, find **Direct cladding** and press **Install**.

3. Restart ENCY. The **Direct cladding** operation appears in the **Additive** section of the New operation window.

4. To use the operation, create a new project, select the "Direct cladding" operation and define the source set of geometric curves sliced into layers inside any CAD system and specify required parameters like tool diameter, cutting speed, printing strategy, sorting, etc. The pages in [docs](docs/index.md) describe the parameters.

To remove the extension, find **Direct cladding** among the installed extensions in **Start page → Extensions**, press **Uninstall** and restart ENCY.

## Build from source instructions

### Prerequisites
1. Install dotnet 10.0 SDK (https://dotnet.microsoft.com/en-us/download/dotnet/10.0)

### Build from command line
1. Start commands\build.cmd.

### Build from Visual Studio Code
1. Open the root folder of the repository in Visual Studio Code. 

2. Open the command palette (Ctrl+Shift+P) and type "Tasks: Run Task" and select "build". Another way is to click on the "Terminal" menu item and select "Run task..." from the drop-down menu, then "build".

## How to debug
1. Download and install the latest version of ENCY (https://encycam.com/download).

2. Open the repo folder in Visual Studio Code.

3. Start debug session using "F5".

4. After the ENCY starts, open the Setup window on the "Extensions" tab and click on the "Install" button. 

5. Select the file "project\main\bin\Debug\DirectCladdingOperationExtension.settings.json"

6. Close the window and ENCY.

7. Start debug session again using "F5".

8. Create and use "Direct cladding" operation.

9. When you click on the "Run" button in ENCY you should get into the "MakeWorkPath" method inside the "project\main\ExtensionToolPathCalculation.cs" file where you can set a breakpoint. 

## Publishing
`commands\store.cmd` builds the folder the store publishes into `out\store`: the extension files, `package.info.json`, the store card's `readme.md` and the `docs` pages. A `v*` tag, or a manual run of `.github/workflows/publish-to-ency-store.yml` on `v3/main`, publishes the next version to the ENCY Extension Store. `sdkVersion` and `targetFramework` in `project\main\package.info.json` must match the project file: the store build stops when they do not.

`commands\pack.cmd` still makes a `.dext` file for installing a local build by hand through the "Extensions" tab of the ENCY settings.
