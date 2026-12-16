#!/bin/bash

# Step-1: Define configuration variables
ami_id="ami-0055977a6e828a4f4"
instance_type="t3.micro"
domain_name="manojops.store"
hosted_zone_id="Z088049226T3V1ZKHL5N3"

# Step-2: Loop through each instance passed as argument
for instance in $@
do
    echo "Creating instance: $instance"

    # Step-3: Launch EC2 instance
    instance_id=$(aws ec2 run-instances \
        --image-id $ami_id \
        --instance-type $instance_type \
        --security-groups "roboshop-common" "roboshop-$instance" \
        --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=roboshop-$instance}]" \
        --query 'Instances[0].InstanceId' \
        --output text
    )

    echo "$instance Instance ID: $instance_id"

    # Step-4: Fetch private IP for backend instances, public IP for frontend
    if [ $instance != "frontend" ]; then
        IP=$(aws ec2 describe-instances \
            --instance-ids $instance_id \
            --query 'Reservations[].Instances[].PrivateIpAddress' \
            --output text
        )
        r53_record="${instance}.${domain_name}"
    else
        IP=$(aws ec2 describe-instances \
            --instance-ids $instance_id  \
            --query 'Reservations[].Instances[].PublicIpAddress' \
            --output text
        )
        r53_record="${domain_name}"
    fi

    # Step-5: Update Route53 DNS record
    echo "Record: ${r53_record}"
    aws route53 change-resource-record-sets \
        --hosted-zone-id $hosted_zone_id \
        --change-batch '{
            "Changes": [
            {
                "Action": "UPSERT",
                "ResourceRecordSet": {
                    "Name": "'$r53_record'",
                    "Type": "A",
                    "TTL": 1,
                    "ResourceRecords": [
                        {
                        "Value": "'$IP'"
                        }
                    ]
                }
            }
            ]
        }'

    echo "Updated R53 record for $instance"
done

