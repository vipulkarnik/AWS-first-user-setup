# Get all 
regions=$(aws account list-regions --query 'Regions[?RegionOptStatus==`ENABLED_BY_DEFAULT`].RegionName' --output text)

for region in $regions
do
echo "--- Region: $region ---"

sgid=$(aws ec2 describe-security-groups --region $region --query 'SecurityGroups[*].[GroupId]' --output text)
aws ec2 delete-security-group --region $region --group-id  $sgid


subid=$( aws ec2 describe-subnets --region $region  --query 'Subnets[*].[SubnetId]' --output text)
for k in $subid
do
aws ec2 delete-subnet --region $region --subnet-id $k
done

igwid=$(aws ec2 describe-internet-gateways --region $region --query 'InternetGateways[*].[InternetGatewayId]' --output text)
vpcs=$(aws ec2 describe-vpcs --region $region --query 'Vpcs[*].[VpcId]' --output text)
aws ec2 detach-internet-gateway --region $region --internet-gateway-id $igwid --vpc-id $vpcs 
aws ec2 delete-internet-gateway --region $region --internet-gateway-id $igwid

# vpcs=$(aws ec2 describe-vpcs --region $region --query 'Vpcs[*].[VpcId]' --output text)
aws ec2 delete-vpc --region $region --vpc-id $vpcs 
done
