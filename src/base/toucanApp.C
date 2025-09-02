#include "toucanApp.h"
#include "Moose.h"
#include "AppFactory.h"
#include "ModulesApp.h"
#include "MooseSyntax.h"

InputParameters
toucanApp::validParams()
{
  InputParameters params = MooseApp::validParams();
  params.set<bool>("use_legacy_material_output") = false;
  params.set<bool>("use_legacy_initial_residual_evaluation_behavior") = false;
  return params;
}

toucanApp::toucanApp(const InputParameters & parameters) : MooseApp(parameters)
{
  toucanApp::registerAll(_factory, _action_factory, _syntax);
}

toucanApp::~toucanApp() {}

void
toucanApp::registerAll(Factory & f, ActionFactory & af, Syntax & syntax)
{
  ModulesApp::registerAllObjects<toucanApp>(f, af, syntax);
  Registry::registerObjectsTo(f, {"toucanApp"});
  Registry::registerActionsTo(af, {"toucanApp"});

  /* register custom execute flags, action syntax, etc. here */
}

void
toucanApp::registerApps()
{
  registerApp(toucanApp);
}

/***************************************************************************************************
 *********************** Dynamic Library Entry Points - DO NOT MODIFY ******************************
 **************************************************************************************************/
extern "C" void
toucanApp__registerAll(Factory & f, ActionFactory & af, Syntax & s)
{
  toucanApp::registerAll(f, af, s);
}
extern "C" void
toucanApp__registerApps()
{
  toucanApp::registerApps();
}
