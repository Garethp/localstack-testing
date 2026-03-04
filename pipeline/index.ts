import { App } from "aws-cdk-lib";
import { DnsStack } from "./DnsStack";

const app = new App();
new DnsStack(app, "dns-stack", {
  env: {
    account: "000000000000",
    region: "eu-west-2",
  },
});
